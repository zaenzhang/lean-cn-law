## 《民法典》第912条：入库仓储物变质或损坏的通知

[官方全文](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)（2020年5月28日通过，2021年1月1日起施行）与[仓内第912条](../../../corpus/civil_code_contracts.md#L1517)逐字核对：

> 第九百一十二条 保管人发现入库仓储物有变质或者其他损坏的，应当及时通知存货人或者仓单持有人。

[模型](../../../CnLaw/Semantics/CivilCommercial/Contracts/WarehouseDamageNotice.lean)的命名空间为 `CnLaw.Semantics.WarehouseDamageNotice`。`assess` 分别输出通知义务 `duty`、收件资格及到达事实 `receipt`、及时性 `timing`。25条公开定理由新版扫描器自动发现并纳入隔离生成的全量公理审计，不手工改写全局清单；[34项合成验收回放](../../../scripts/judgments/warehouse_damage_notice_1583.lean)对应[认领 #1583](https://github.com/lean-cn-law/lean-cn-law/issues/1583)，不是裁判文书或真实个案结论。

| 条文及核验维度 | 输入和输出口径 | 对应定理 |
|---|---|---|
| 保管人发现入库物变质或其他损坏 | `stored` 与 `Discovery` 分开；已发现但时点待核仍为 `required`；两种损坏形态同等触发 | `duty_required_iff`、`discovered_requires_notice`、`damage_kinds_equivalent`、`discovery_time_does_not_change_duty` |
| 未发现、缺证、冲突 | 已核定未发现为 `notTriggered`，发现事实缺证为 `undetermined`，相互矛盾材料为 `conflict`；入库缺证不被损坏事实补足 | `undiscovered_and_unknown_distinct`、`storage_unknown_preserved`、`not_stored_not_triggered`、`duty_conflict_preserved` |
| 存货人或者仓单持有人 | 两种身份择一可满足资格维度；无授权无关第三人不能代替；身份或授权未核保留待核 | `qualified_recipient_iff`、`statutory_recipient_suffices`、`verified_attribution_suffices`、`unrelated_recipient_rejected`、`recipient_uncertainty_preserved` |
| 通知实际到达与尚未通知 | `delivered` 仅用于已核实本次通知到达；仅发出但到达未核为 `unverified`；未通知不自动裁定逾期 | `notification_states_distinct`、`no_notice_does_not_decide_lateness`、`duty_independent_of_notification` |
| 及时通知的时间和评价依据 | 缺发现时间、缺通知时间、两者均缺分别保留；同一事件的通知早于发现标记冲突；不设小时或日数阈值 | `missing_times_preserved`、`timing_conflict_preserved`、`reversed_times_conflict`、`timeliness_uses_external_finding`、`evidence_and_discretion_distinct` |
| 结论必要条件与非空见证 | `timely` 必须有已触发义务和合格到达事实；及时、时点待核及四种义务输出均有类型内见证 | `timely_requires_duty_and_qualified_receipt`、`timely_branch_nonempty`、`unknown_discovery_time_nonempty`、`duty_branches_nonempty` |

**外部事实边界。** 发现者为保管人，通知内容针对同一仓储物、同一变质或损坏事件，通知行为归属于该保管人。主体身份按本次通知时的本案关系核定。`verifiedRepresentative p` 仅表示外部已核实该次代收有效归属于法定主体 `p`，不是本模型推定代理权；缺少该归属依据时必须填 `unverified`。

**时间与裁量。** 时间值是同一外部时间轴上的非负整数位置，可以用已核定的相对位置；不是法定日数，也不强制具体钟点格式。时间 `unknown` 表示缺少足以核对先后及及时性的时间依据。即使夹具给出 `timely` 标签，仍须先补足本次核验的时间证据；这只暂缓及时性核验，不否认已产生的通知义务，也不直接判定违法。时间先后已核定后，事实材料不足 (`evidenceMissing`) 与事实具备但有待裁量 (`discretionPending`) 分开。同一时间位置并不意味着同一瞬间，不能由相等值自行认定及时。

本专题无金额计算，不以过错、损失额、危及其他仓储物或紧急性作为第912条触发条件。未发现仅表示本条的发现要件尚未成立，不评价其他检查或保管义务。第913条催告及紧急处置、第917条及其他条款赔偿均排除。未新增立法缺陷、解释空白或修法建议；及时性属于保留给具体事实评价的裁量。
