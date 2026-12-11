import CnLaw.Semantics.PrivateLending
import CnLaw.Semantics.DoubleInsurance
import CnLaw.Semantics.ThirdPartyWorkInjury

/-!
六件公开裁判的争点复测。仓库根目录执行 `lake build`，再执行
`lake env lean --run scripts/replay_judgments.lean`。逐项核对已裁判的争点、
裁判前待认定的事实及模型的适用范围。任一项不符，返回 1。
金额用分，利率用基点，日期用 YYYYMMDD 比较先后。
-/

open CnLaw.Semantics.PrivateLending CnLaw.Semantics.DoubleInsurance
open CnLaw.Semantics.ThirdPartyWorkInjury

private def compareResult {α : Type} [DecidableEq α] [Repr α]
    (label : String) (actual expected : α) : IO Bool := do
  let agrees := decide (actual = expected)
  let status := if agrees then "一致" else "差异"
  IO.println s!"[{status}] {label}  实际={repr actual}  预期={repr expected}"
  return agrees

-- 肃州区法院（2023）甘0902民初8701号。判决给出本金、起止日、364天和年利率。
-- https://zh.wikisource.org/wiki/甘肃省酒泉市肃州区人民法院（2023）甘0902民初8701号民事判决书
private def suzhou : IO Bool := do
  let outcome := overdueInterest true .absent .absent 20220911 20230909 365 365 (some true)
  let ruleMatches ← compareResult "肃州：起算日、利率" outcome (.contemporaneousLpr 20220911 365)
  let .contemporaneousLpr _ bps := outcome | return false
  -- 将模型给出的利率代入判决采用的365天年基准。交叉相乘保留精度。
  let principalFen := 2_500_000
  let amountMatches := principalFen * bps * 364 == 91_000 * 10_000 * 365
  IO.println s!"    按判决日数独立复算 910 元：{amountMatches}"
  return ruleMatches && amountMatches

-- 长乐区法院（2022）闽0112民初2930号。欠条写有数值但未写计息单位。
-- 两次均保留欠条原始事实。第二次另录法院对两名自然人借期内利息约定的认定。
-- https://zh.wikisource.org/wiki/张某文与李某玉民间借贷纠纷一审民事判决书
private def changle (finding : Option TermRateFinding) (formationLpr : Nat) :
    TermInterestDecision × OverdueDecision :=
  let lprOn := fun day => if day = 20220702 then 370 else formationLpr
  (termInterestWithFinding true true .rateUnresolved finding formationLpr,
   overdueInterestAtWithFinding true .rateUnresolved .absent finding
     20211231 20220702 20221024 lprOn (some true))

example (formationLpr : Nat) :
    changle none formationLpr = (.determineFromEvidence, .determineTermAgreement) ∧
    changle (some .noEnforceableTermRate) formationLpr =
      (.unsupported, .contemporaneousLpr 20220702 370) := ⟨rfl, rfl⟩

-- 德惠市法院（2022）吉0183民初1869号。两份家庭财产保单均承保这位房主的房屋。
-- 只把房屋的保险价值与房屋的保额放入同一组。法院另用多项目合计保额分摊含鉴定费的损失。
-- https://zh.wikisource.org/wiki/吉林省德惠市人民法院（2022）吉0183民初1869号民事判决书
private def dehui : IO Bool := do
  let house : Risk := ⟨1, 1, some ⟨1, .ownership⟩, 1⟩
  let facts : Portfolio := ⟨[⟨1, house, 11_000_000⟩, ⟨2, house, 5_500_000⟩], 11_967_733, some 2⟩
  let qualifies ← compareResult "德惠：房屋分项构成重复保险" (decide (Qualifies facts)) true
  -- 判决采用的总损失及权重。此处独立算到分，不把房屋价值冒充整个组合的价值。
  let denominator := 156_000 + 82_000
  let amountFen := (13_228_533 * 156_000 + denominator / 2) / denominator
  let amountMatches ← compareResult "德惠：按裁判的多项目公式独立复算（分）" amountFen 8_670_803
  return qualifies && amountMatches

-- 上海金融法院（2025）沪74民终147号。以下编号只编码相同／不同。
-- 设备业主和搬运商分别投保。同一套传输腔室、同一所有权利益、同一事故。
-- 法院认定两单均足额。02M 有六家共保人，首席承保 30%；055 由另一保险人承保。
-- https://www.hshfy.sh.cn/shfy/web/flws_view.jsp?pa=adGFoPaOoMjAyNaOpu6Y3NMPx1tUxNDe6xSZ3c3hoPTIPdcssz
private def shanghai : IO Bool := do
  let ownerPolicy : Risk := ⟨1, 1, some ⟨1, .ownership⟩, 1⟩
  let moverPolicy : Risk := ⟨2, 1, some ⟨1, .ownership⟩, 1⟩
  let valueFen := 1_645_413_000
  let lead02M : Cover := ⟨1, ownerPolicy, valueFen * 30 / 100⟩
  let insurer055 : Cover := ⟨2, moverPolicy, valueFen⟩
  -- 仅取两个不同保险人分别在两单承保的已知份额，保额下界已经超过保险价值。
  let known : Portfolio := ⟨[lead02M, insurer055], valueFen, some 2⟩
  let contracts ← compareResult "上海：02M共保单与055保单为两份独立合同"
    (multipleContracts known) (some true)
  let matching ← compareResult "上海：投保人不同，两单就同一套腔室、同一业主的所有权和同一事故重合"
    (ownerPolicy.policyholder != moverPolicy.policyholder, sameRisk known.rows) (true, true)
  let lowerBoundExceedsValue := validLedger known && decide (exceedsValueWithMultipleInsurers known)
  let threshold ← compareResult "上海：两个不同保险人的已知保额下界已经超过腔室价值"
    lowerBoundExceedsValue true
  let qualifies ← compareResult "上海：用上述两份已知承保份额核对法院的重复保险认定"
    (decide (Qualifies known)) true
  -- 逐保险人结算还需归并两单下各主体的有效保额。目前仅录入两个已知份额。
  -- 判决另列定损、免赔和保险人间追偿，均不能直接充当此入口的应赔总额。
  let route := settle .ordinaryProperty .incomplete (some known) none .otherAgreement
  let pending ← compareResult "上海：共保份额未完整归并时，逐保险人结算待核" route .pending
  return contracts && matching && threshold && qualifies && pending

-- 枣庄市市中区法院行政庭公开的工伤医疗费用案。公开稿未列行政案号。
-- 家属已起诉第三人，经办机构援引该诉讼拒付。部分医疗费已实际支付，案情未给出
-- 审核后的逐笔账单分配。法院责令在60日内审核并支付，未直接判给主张的具体金额。
-- 对任意账单数额验证“实付分配待核”这一项；程序判令超出模型输出范围。
-- https://www.sdcourt.gov.cn/lymyfy/402927/402917/8654149/2022071909190033451.pdf
private def zaozhuang (billFen : Nat) (receipt : Option Bool) : PaymentRefusalReview :=
  reviewPaymentRefusal true true ⟨some true, receipt⟩ (.medical billFen none)

example (billFen : Nat) (receipt : Option Bool) : zaozhuang billFen receipt = .needsPaymentEvidence := rfl

-- 金川县法院（2021）川3226行初9号。经办机构依据已获民事赔偿对伤残待遇补差，
-- 其核定理由与“已经起诉第三人”不同。法院撤销核定表并责令重新核定、支付。
-- https://zh.wikisource.org/wiki/刘福蕾、金川县社会保险事务中心民政行政管理(民政)行政一审行政判决书
private def jinchuan (suit : Option Bool) : PaymentRefusalReview :=
  reviewPaymentRefusal true false ⟨suit, some true⟩ .nonmedical

example (suit : Option Bool) : jinchuan suit = .outsideParagraph := rfl

def main : IO UInt32 := do
  let suzhouOk ← suzhou
  let changleRaw ← compareResult "长乐：仅凭欠条，借期内利息及逾期计息依据均待认定"
    (changle none 380) (.determineFromEvidence, .determineTermAgreement)
  let changleJudged ← compareResult "长乐：录入法院对借期内利率的认定后核对两项请求"
    (changle (some .noEnforceableTermRate) 380)
    (.unsupported, .contemporaneousLpr 20220702 370)
  let dehuiOk ← dehui
  let shanghaiOk ← shanghai
  -- 以原告所举医疗费用总额作一例。部分费用确已支付，各笔分配仍待审核。
  let zaozhuangOk ← compareResult "枣庄：医疗费实际支付的分配待核（法院责令60日内审核并支付）"
    (zaozhuang 25_708_373 (some true)) .needsPaymentEvidence
  let jinchuanOk ← compareResult "金川：按民事赔偿补差超出本款模型范围（法院撤销核定表并责令重核）"
    (jinchuan none) .outsideParagraph
  return if suzhouOk && changleRaw && changleJudged && dehuiOk && shanghaiOk &&
    zaozhuangOk && jinchuanOk then 0 else 1
