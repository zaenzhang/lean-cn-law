import Init

/-!
# 入库仓储物变质或损坏的通知 / Notice of deterioration or damage in storage

《中华人民共和国民法典》第912条（2021年1月1日起施行）：
“保管人发现入库仓储物有变质或者其他损坏的，应当及时通知存货人或者仓单持有人。”

逐字对照 `corpus/civil_code_contracts.md` 与广东省通信管理局官方全文：
https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html

仅核验第912条。发现者为保管人，通知内容针对同一仓储物、同一变质或损坏事件，
通知行为归属于该保管人，均是输入语义。`delivered` 是已核实通知到达，不能仅凭发出填入。
主体身份、代表人的有效代收归属和及时性由外部核定；不从名称、称谓或时间差推定。

时间采用同一外部时间轴上的 `Nat` 位置（可用已核定的相对位置），不是法定日数。
`unknown` 表示缺少足以核对先后及及时性的时间证据，不要求提供特定格式的钟点记录。
已知发现但时点待核仍产生通知义务；缺少时间依据时仅暂缓核验及时性，不判断违法。
未通知与通知证据不足不同；未通知本身也不自动推出已逾期。

第913条的危及其他物品、催告及紧急处置，第917条及其他条款的赔偿均不在模型内。
无金额计算，也不以过错、损失额、危及其他仓储物或紧急性作为本条触发条件。
这是既有规则核验；证据缺口、冲突和及时性裁量均不构成立法缺陷结论。
-/

namespace CnLaw.Semantics.WarehouseDamageNotice

/-- 肯定、否定、缺证、事实冲突四种事实状态。 -/
inductive Fact where
  | yes | no | unknown | conflict
  deriving DecidableEq, Repr

/-- 已核定值、缺证与相互冲突的材料；不把缺证解释为零或否定。 -/
inductive Evidence (α : Type) where
  | known (value : α)
  | unknown
  | conflict
  deriving DecidableEq, Repr

/-- 两种法定损坏形态均可触发通知，不另加程度门槛。 -/
inductive DamageKind where
  | deterioration | otherDamage
  deriving DecidableEq, Repr

/-- `notDiscovered` 是已核定未发现，不表示仓储物完好或没有其他保管义务。 -/
inductive Discovery where
  | discovered (kind : DamageKind) (time : Evidence Nat)
  | notDiscovered
  | unknown
  | conflict
  deriving DecidableEq, Repr

/-- 两种法定收件身份是替代资格，不要求同时通知二者。 -/
inductive StatutoryRecipient where
  | depositor | warehouseReceiptHolder
  deriving DecidableEq, Repr

/-- 身份均针对本次通知时的本案主体。
`verifiedRepresentative p` 仅接收外部已核实有效归属于法定主体 `p` 的代收事实，
不在此裁定代理权。授权/身份尚未核实应填 `unverified`。
`unrelatedWithoutAuthority` 明确排除任何有效代收授权。 -/
inductive Recipient where
  | direct (principal : StatutoryRecipient)
  | verifiedRepresentative (principal : StatutoryRecipient)
  | unrelatedWithoutAuthority
  | unverified
  | conflict
  deriving DecidableEq, Repr

/-- 对本次通知的外部认定；证据不足与事实已具备但尚待裁量分别保留。 -/
inductive TimelinessFinding where
  | timely | late | evidenceMissing | discretionPending | conflict
  deriving DecidableEq, Repr

/-- `unverified` 包括仅能证明发出、尚不能证明是否到达的情形。
`notMade` 则是已核定尚未通知，二者不得互换。 -/
inductive Notification where
  | delivered (recipient : Recipient) (time : Evidence Nat) (finding : TimelinessFinding)
  | notMade
  | unverified
  | conflict
  deriving DecidableEq, Repr

structure Case where
  /-- 该物在本次发现所指时段已入库；未入库或缺证不得补造。 -/
  stored : Fact
  discovery : Discovery
  notification : Notification
  deriving DecidableEq, Repr

inductive DutyStatus where
  | required | notTriggered | undetermined | conflict
  deriving DecidableEq, Repr

inductive ReceiptStatus where
  | qualified | unqualified | notNotified | unverified | conflict
  deriving DecidableEq, Repr

inductive TimingStatus where
  | timely | late
  | discoveryTimeMissing | noticeTimeMissing | bothTimesMissing
  | evidenceMissing | discretionPending | conflict | notAssessed
  deriving DecidableEq, Repr

/-- 三个维度分开：发现时点待核不吞掉义务；收件人缺陷不吞掉已知发现。 -/
structure Report where
  duty : DutyStatus
  receipt : ReceiptStatus
  timing : TimingStatus
  deriving DecidableEq, Repr

/-- 第912条触发核验。时点证据用于后续及时性核查，不是发现事实的替代项。 -/
def noticeDuty (stored : Fact) (discovery : Discovery) : DutyStatus :=
  match stored, discovery with
  | .conflict, _ | _, .conflict => .conflict
  | .no, _ | _, .notDiscovered => .notTriggered
  | .yes, .discovered _ _ => .required
  | _, _ => .undetermined

def recipientStatus : Recipient → Fact
  | .direct _ | .verifiedRepresentative _ => .yes
  | .unrelatedWithoutAuthority => .no
  | .unverified => .unknown
  | .conflict => .conflict

/-- 仅核验已有到达事实能否归属于本条合格收件人，不认定及时性。 -/
def receiptStatus : Notification → ReceiptStatus
  | .notMade => .notNotified
  | .unverified => .unverified
  | .conflict => .conflict
  | .delivered r _ _ =>
    match recipientStatus r with
    | .yes => .qualified
    | .no => .unqualified
    | .unknown => .unverified
    | .conflict => .conflict

/-- 先保留冲突和时间证据缺口，时间先后成立后才读取外部及时性认定。
通知先于该次发现属于本接口同一事件记录的冲突；不倒推为及时通知。
时间差大小不决定及时或迟延，也没有预设的小时/日数阈值。 -/
def reviewTimes (discovered notified : Evidence Nat) (finding : TimelinessFinding) : TimingStatus :=
  match discovered, notified, finding with
  | .conflict, _, _ | _, .conflict, _ | _, _, .conflict => .conflict
  | .unknown, .unknown, _ => .bothTimesMissing
  | .unknown, _, _ => .discoveryTimeMissing
  | _, .unknown, _ => .noticeTimeMissing
  | .known d, .known n, finding =>
    if n < d then .conflict
    else match finding with
    | .timely => .timely
    | .late => .late
    | .evidenceMissing => .evidenceMissing
    | .discretionPending => .discretionPending
    | .conflict => .conflict

/-- 未确认本条义务或尚无合格到达事实时，不作本条及时履行的结论。 -/
def timingStatus (c : Case) : TimingStatus :=
  if noticeDuty c.stored c.discovery = .required ∧ receiptStatus c.notification = .qualified then
    match c.discovery, c.notification with
    | .discovered _ d, .delivered _ n finding => reviewTimes d n finding
    | _, _ => .notAssessed
  else .notAssessed

def assess (c : Case) : Report :=
  ⟨noticeDuty c.stored c.discovery, receiptStatus c.notification, timingStatus c⟩

/-- 本条义务成立的充要条件，不添加发现时刻已知或损失条件。 -/
theorem duty_required_iff (stored : Fact) (discovery : Discovery) :
    noticeDuty stored discovery = .required ↔
      stored = .yes ∧ ∃ kind time, discovery = .discovered kind time := by
  cases stored <;> cases discovery <;> simp [noticeDuty]

/-- 发现时间取任意证据状态，已确认的发现仍触发义务。 -/
theorem discovered_requires_notice (kind : DamageKind) (time : Evidence Nat) :
    noticeDuty .yes (.discovered kind time) = .required := by
  rfl

/-- 变质与其他损坏不设不同的通知门槛。 -/
theorem damage_kinds_equivalent (stored : Fact) (time : Evidence Nat) :
    noticeDuty stored (.discovered .deterioration time) =
      noticeDuty stored (.discovered .otherDamage time) := by
  cases stored <;> rfl

/-- 时间缺证或冲突不会把已确认发现变为“未发现”。 -/
theorem discovery_time_does_not_change_duty (stored : Fact) (kind : DamageKind)
    (first second : Evidence Nat) :
    noticeDuty stored (.discovered kind first) = noticeDuty stored (.discovered kind second) := by
  cases stored <;> rfl

/-- 已核定未发现与发现事实缺证分开，不推论其他保管义务。 -/
theorem undiscovered_and_unknown_distinct :
    noticeDuty .yes .notDiscovered = .notTriggered ∧
    noticeDuty .yes .unknown = .undetermined := by
  decide

/-- 入库事实缺证不能因已知损坏而补足。 -/
theorem storage_unknown_preserved (kind : DamageKind) (time : Evidence Nat) :
    noticeDuty .unknown (.discovered kind time) = .undetermined := by
  rfl

/-- 已核定未入库在没有相反冲突材料时不触发本条。 -/
theorem not_stored_not_triggered (discovery : Discovery) (h : discovery ≠ .conflict) :
    noticeDuty .no discovery = .notTriggered := by
  cases discovery <;> simp_all [noticeDuty]

/-- 入库或发现事实冲突独立输出，不合并为缺证或否定。 -/
theorem duty_conflict_preserved (stored : Fact) (discovery : Discovery) :
    noticeDuty .conflict discovery = .conflict ∧
    noticeDuty stored .conflict = .conflict := by
  cases stored <;> cases discovery <;> simp [noticeDuty]

/-- 资格要件：法定主体直接收件，或已由外部核实有效归属于该主体的代收。 -/
theorem qualified_recipient_iff (r : Recipient) :
    recipientStatus r = .yes ↔
      (∃ p, r = .direct p) ∨ (∃ p, r = .verifiedRepresentative p) := by
  cases r <;> simp [recipientStatus]

/-- 对任何一种法定身份，单独通知该主体即可满足本条收件资格维度。 -/
theorem statutory_recipient_suffices (p : StatutoryRecipient)
    (time : Evidence Nat) (finding : TimelinessFinding) :
    receiptStatus (.delivered (.direct p) time finding) = .qualified := by
  rfl

/-- 有效代收是外部先决事实；本定理不证明或推定代理权存在。 -/
theorem verified_attribution_suffices (p : StatutoryRecipient)
    (time : Evidence Nat) (finding : TimelinessFinding) :
    receiptStatus (.delivered (.verifiedRepresentative p) time finding) = .qualified := by
  rfl

/-- 无授权无关第三人的到达事实，任意时点与及时性标签均不能代替合格收件人。 -/
theorem unrelated_recipient_rejected (stored : Fact) (discovery : Discovery)
    (time : Evidence Nat) (finding : TimelinessFinding) :
    assess ⟨stored, discovery, .delivered .unrelatedWithoutAuthority time finding⟩ =
      ⟨noticeDuty stored discovery, .unqualified, .notAssessed⟩ := by
  simp [assess, receiptStatus, recipientStatus, timingStatus]

/-- 身份/授权未核与身份材料冲突分别保留。 -/
theorem recipient_uncertainty_preserved (time : Evidence Nat) (finding : TimelinessFinding) :
    receiptStatus (.delivered .unverified time finding) = .unverified ∧
    receiptStatus (.delivered .conflict time finding) = .conflict := by
  exact ⟨rfl, rfl⟩

/-- 未通知、未能核实通知及通知材料冲突互不混同。 -/
theorem notification_states_distinct :
    receiptStatus .notMade = .notNotified ∧
    receiptStatus .unverified = .unverified ∧
    receiptStatus .conflict = .conflict := by
  decide

/-- 未通知只输出尚未通知，不自行计算逾期。 -/
theorem no_notice_does_not_decide_lateness (stored : Fact) (discovery : Discovery) :
    assess ⟨stored, discovery, .notMade⟩ =
      ⟨noticeDuty stored discovery, .notNotified, .notAssessed⟩ := by
  simp [assess, receiptStatus, timingStatus]

/-- 时间证据缺口逐项保留；显式相反材料由冲突分支处理。 -/
theorem missing_times_preserved (d n : Nat) (finding : TimelinessFinding)
    (h : finding ≠ .conflict) :
    reviewTimes .unknown (.known n) finding = .discoveryTimeMissing ∧
    reviewTimes (.known d) .unknown finding = .noticeTimeMissing ∧
    reviewTimes .unknown .unknown finding = .bothTimesMissing := by
  cases finding <;> simp_all [reviewTimes]

/-- 任一时间材料冲突，或及时性认定相互冲突，不能得到及时或迟延结论。 -/
theorem timing_conflict_preserved (d n : Evidence Nat) (finding : TimelinessFinding) :
    reviewTimes .conflict n finding = .conflict ∧
    reviewTimes d .conflict finding = .conflict ∧
    reviewTimes d n .conflict = .conflict := by
  cases d <;> cases n <;> cases finding <;> simp [reviewTimes]

/-- 同一事件的通知早于发现，先后记录冲突；不将其当成更及时。 -/
theorem reversed_times_conflict (d n : Nat) (finding : TimelinessFinding) (h : n < d) :
    reviewTimes (.known d) (.known n) finding = .conflict := by
  cases finding <;> simp [reviewTimes, h]

/-- 对任意不倒置的时间位置，及时或迟延均取决于本次通知的外部认定。
同一组时间可承载两种不同的已核定个案结论，因而不存在内置时间差阈值。 -/
theorem timeliness_uses_external_finding (d n : Nat) (h : d ≤ n) :
    reviewTimes (.known d) (.known n) .timely = .timely ∧
    reviewTimes (.known d) (.known n) .late = .late := by
  simp [reviewTimes, Nat.not_lt_of_ge h]

/-- 时间已核定时，事实材料不足与有待裁量仍分别输出。 -/
theorem evidence_and_discretion_distinct (d n : Nat) (h : d ≤ n) :
    reviewTimes (.known d) (.known n) .evidenceMissing = .evidenceMissing ∧
    reviewTimes (.known d) (.known n) .discretionPending = .discretionPending := by
  simp [reviewTimes, Nat.not_lt_of_ge h]

/-- “及时”的核验结论必须同时具有已触发义务与合格通知到达事实。 -/
theorem timely_requires_duty_and_qualified_receipt (c : Case) (h : (assess c).timing = .timely) :
    (assess c).duty = .required ∧ (assess c).receipt = .qualified := by
  change timingStatus c = .timely at h
  change noticeDuty c.stored c.discovery = .required ∧ receiptStatus c.notification = .qualified
  by_cases hg : noticeDuty c.stored c.discovery = .required ∧ receiptStatus c.notification = .qualified
  · exact hg
  · simp [timingStatus, hg] at h

/-- 通知怎样变化都不改变已经核定的发现触发要件。 -/
theorem duty_independent_of_notification (stored : Fact) (discovery : Discovery)
    (first second : Notification) :
    (assess ⟨stored, discovery, first⟩).duty = (assess ⟨stored, discovery, second⟩).duty := by
  rfl

/-- 合成验收夹具，时间10/11仅为外部时间轴位置，不代表法定宽限日数。 -/
def sample (recipient : Recipient := .direct .depositor) : Case :=
  ⟨.yes, .discovered .deterioration (.known 10), .delivered recipient (.known 11) .timely⟩

/-- 合格通知条件存在真实类型内见证，证明没有以不可满足前提构造空真。 -/
theorem timely_branch_nonempty :
    ∃ c : Case, (assess c).duty = .required ∧
      (assess c).receipt = .qualified ∧ (assess c).timing = .timely := by
  exact ⟨sample, by decide⟩

/-- “发现已知、时点待核”也有非空见证，义务与及时性缺口并存。 -/
theorem unknown_discovery_time_nonempty :
    ∃ c : Case, (assess c).duty = .required ∧
      (assess c).receipt = .qualified ∧ (assess c).timing = .discoveryTimeMissing := by
  exact ⟨{ sample with discovery := .discovered .deterioration .unknown }, by decide⟩

/-- 四种义务输出均有可执行见证，不把未发现、缺证与冲突折叠。 -/
theorem duty_branches_nonempty (status : DutyStatus) :
    ∃ c : Case, (assess c).duty = status := by
  cases status with
  | required => exact ⟨sample, rfl⟩
  | notTriggered => exact ⟨{ sample with discovery := .notDiscovered }, rfl⟩
  | undetermined => exact ⟨{ sample with discovery := .unknown }, rfl⟩
  | conflict => exact ⟨{ sample with discovery := .conflict }, rfl⟩

end CnLaw.Semantics.WarehouseDamageNotice
