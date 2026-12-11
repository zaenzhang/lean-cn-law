# 法条与 Lean 4 形式化声明映射表（Legal Mapping）

本索引提供中国现行法律条文（`corpus/*.md`）与仓库内 Lean 4 模块、结构化数据、可执行函数及证明定理的双向检索，方便法学审阅者核对“哪一条法条对应哪一段代码与定理”。

---

## 一、全量骨架层（自动抽取与内核校验）

| 官方文本文件 | `lexifina/china-law` 对应路径 | Lean 4 骨架模块 | 条文数 | 款数 | 编号连续性定理 |
|---|---|---|---:|---:|---|
| [`corpus/labor_contract_law.md`](../corpus/labor_contract_law.md) | `法律/劳动合同法` | `CnLaw.Generated.LaborContractLaw` | 98 | 152 | `labor_contract_law_numbering_ok` |
| [`corpus/labor_contract_law_impl.md`](../corpus/labor_contract_law_impl.md) | `行政法规/中华人民共和国劳动合同法实施条例` | `CnLaw.Generated.LaborContractLawImpl` | 38 | 40 | `labor_contract_law_impl_numbering_ok` |
| [`corpus/income_tax_law.md`](../corpus/income_tax_law.md) | `法律/个人所得税法` | `CnLaw.Generated.IncomeTaxLaw` | 22 | 43 | `income_tax_law_numbering_ok` |
| [`corpus/income_tax_impl.md`](../corpus/income_tax_impl.md) | `行政法规/中华人民共和国个人所得税法实施条例` | `CnLaw.Generated.IncomeTaxImpl` | 36 | 52 | `income_tax_impl_numbering_ok` |
| [`corpus/civil_code_succession.md`](../corpus/civil_code_succession.md) | `法律/民法典`（第1119–1163条） | `CnLaw.Generated.CivilCodeSuccession` | 45 | 71 | `civil_code_succession_numbering_ok` |
| [`corpus/civil_code_succession_interp1.md`](../corpus/civil_code_succession_interp1.md) | `司法解释/最高人民法院关于适用《中华人民共和国民法典》继承编的解释（一）` | `CnLaw.Generated.CivilCodeSuccessionInterp1` | 45 | 52 | `civil_code_succession_interp1_numbering_ok` |

跨文本结构证明位于 [`CnLaw/Generated/SkeletonProofs.lean`](../CnLaw/Generated/SkeletonProofs.lean)：
- `all_resolved_refs_sound`（证明全部 90 处体内唯一去重交叉引用目标真实存在且现行有效）
- `labor_hierarchy_ok`、`tax_hierarchy_ok`、`succession_hierarchy_ok`（证明上下位法效力位阶一致）

---

## 二、《劳动合同法》及《实施条例》语义映射（`CnLaw/Semantics/LaborContract.lean`）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《劳动合同法》第12条、第19条第1/3款、第70条 | 合同类型与最长试用期上限（1/2/6个月、非全日制与任务型0个月） | `ContractKind`, `maxProbationMonths` | `probation_cliff_at_36_months` |
| 《劳动合同法》第20条 + 《实施条例》第15条 | 试用期工资底线（80%与当地最低工资） | `minProbationWageFen` | — |
| 《劳动合同法》第14条第2款第(三)项 + 第44条第(一)项 | 连续两次固定期限合同续订无固定期限的北京/上海口径分歧 | `Art14SecondTermInterpretation`, `mustSignOpenEnded` | `art14_interpretation_divergence` |
| 《劳动合同法》第47条第1款、第2款 | 经济补偿计算（半月折算、3倍社平与12年双封顶） | `Tenure`, `countedHalfMonths`, `severanceFen` | `severance_monotone_when_tenure_le_12y`, `severance_non_monotone_cliff`, `severance_cliff_concrete_20y` |
| 《劳动合同法》第47条第2款（修法草案补丁） | 方案 A（解除12年耦合）与方案 B（统一36倍社平总额上限） | `severancePatchedFen`, `severancePatchedTotalCapFen` | `severance_patched_monotone_wage`, `severance_patched_monotone_tenure`, `severance_total_cap_monotone_wage`, `severance_total_cap_monotone_tenure` |
| 《劳动合同法》第87条 + 《实施条例》第25条 | 违法解除/终止赔偿金（2N） | `unlawfulTerminationDamagesFen` | `unlawful_damages_eq_two_times_severance` |
| 《劳动合同法》第40条、第47条第3款 + 《实施条例》第20条 | 代通知金（上月工资）vs 经济补偿（12个月均薪）口径对比及统一补丁 | `noticePayFen`, `avg12MonthWageFen`, `noticePayPatchedFen` | `notice_pay_base_divergence`, `notice_pay_patched_eq_severance_base` |
| 《劳动合同法》第82条第1款 + 《实施条例》第6条、第7条 | 未签书面合同双倍工资差额月数上限（11个月） | `doubleWagePenaltyMonths` | `double_wage_max_11_months` |

---

## 三、《个人所得税法》及年终奖政策映射（`CnLaw/Semantics/IncomeTax.lean`）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《个人所得税法》第2条第1款第1–4项、第6条第2款 | 综合所得（工资100%、劳务80%、特许权80%、稿酬56%） | `ComprehensiveGross`, `comprehensiveIncomeAmountFen` | — |
| 《暂行办法》（国发〔2023〕13号提高标准后）第20条 | 七项专项附加扣除与房贷/房租互斥 | `SpecialAdditionalDeductions`, `specialAdditionalTotalFen` | — |
| 《个人所得税法》第3条第(一)项、第6条第1款第(一)项及税率表一 | 7级超额累进速算扣除法 vs 逐级分段累加法 | `comprehensiveTaxQuickFen`, `comprehensiveTaxBracketSumFen`, `comprehensiveNetFen` | `comprehensive_quick_eq_bracket_sum`, `comprehensive_net_monotone`, `comprehensive_net_strictly_monotone_yuan` |
| 财税〔2018〕164号 & 财政部 税务总局公告2023年第30号 | 年终奖单独计税公式与6大跳档悬崖 | `bonusSeparateTaxFen`, `bonusSeparateNetFen` | `bonus_cliff_36k` .. `bonus_cliff_960k`, `bonus_all_six_cliffs` |
| 年终奖政策衔接修法草案 | 将月速算扣除数修正为 `12 × 月速算扣除数` | `bonusPatchedTaxFen`, `bonusPatchedNetFen` | `bonus_patched_monotone`, `bonus_patched_strictly_monotone_yuan` |
| 《个人所得税法》第6条第1款第(一)项 vs 2023年第30号公告第2条 | 低薪“负税基陷阱”与自动择优 | `totalTaxSeparateFen`, `totalTaxCombinedFen`, `optimalBonusChoice` | `optimalBonusChoice_spec`, `combined_zero_when_total_le_deduction`, `separate_tax_negative_base_trap` |

---

## 四、《民法典》第六编（继承）及司法解释（一）映射（`CnLaw/Semantics/Succession.lean`）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《民法典》第1123条 | 遗赠扶养协议 > 遗嘱/遗赠 > 法定继承 | `SuccessionMode`, `resolveSuccessionMode` | `mode_priority_agreement` |
| 《民法典》第1125条第1–2款 | 继承权绝对丧失（1-2项）与宽恕恢复（3-5项） | `DisqualifyReason`, `retainsRight` | `absolute_cannot_be_forgiven`, `relative_forgiven_restores` |
| 《民法典》第1127、1128、1129、1130(1)、1155、1160条 | 法定继承均等基准全量分配（直系无限代位、旁系1代代位、丧偶儿媳/女婿、胎儿保留份、收归国有/集体；不含酌情增减分产） | `LinealDescendant`, `SiblingBranch`, `FamilyCase`, `statutoryDistribute` | `statutory_shares_conserved`, `second_order_zero_when_first_order_present`, `subrogation_branch_sum_eq_share`, `subrogation_per_stirpes_conserved` |
| 《民法典》第1121条第2款（及补丁草案） | 同一事件死亡先后推定漏洞（均无其他继承人死锁 + 非传递性） | `diesBeforeLiteral`, `mutuallyEligible`, `resolveDeathOrderPatched` | `art1121_both_no_other_heirs_contradiction`, `art1121_kinship_not_transitive`, `art1121_patched_asymmetric` |
| 《民法典》第1134–1137条、第1142条第3款（及补丁） | 遗嘱日期仅到“年、月、日”导致同日多份抵触遗嘱无唯一最大值 | `FormalWill`, `dateLater`, `resolveConflictingWillsPatched` | `art1142_same_day_wills_no_unique_latest`, `art1142_patched_strict_later_wins`, `art1142_patched_same_day_conflict_symmetric` |
| 《民法典》第1124条第1款 vs 第2款 | 沉默期限与推定相反：遗产处理前未书面放弃视为接受 vs 知悉后60日未表示视为放弃 | `silenceOutcomeAfterDeadline` | `art1124_silence_asymmetry` |
| 《民法典》第1128条第1款 vs 第2款 | 直系代位无限深度 vs 旁系代位截断于第1代 | `canSubrogateAtDepth` | `art1128_subrogation_depth_asymmetry` |

---

<!-- phase:v0.2 -->

## 五、《企业破产法》骨架与语义映射（`CnLaw/Semantics/Bankruptcy.lean`，第二阶段 v0.2 增量）

[公司资本、股份回购和破产重整六项条件](https://github.com/lean-cn-law/lean-cn-law/blob/main/docs/commercial-rules.md)

### 1. 语料骨架与交叉引用验证

| 官方文本文件 | `lexifina/china-law` 对应路径 | Lean 4 骨架模块 | 条文数 | 款数 | 编号连续性定理 |
|---|---|---|---:|---:|---|
| [`corpus/enterprise_bankruptcy_law.md`](../corpus/enterprise_bankruptcy_law.md) | `法律/企业破产法` | `CnLaw.Generated.EnterpriseBankruptcyLaw` | 136 | 231 | `enterprise_bankruptcy_law_numbering_ok` |

- `all_resolved_refs_sound`（在第一期 90 处基础上新增《企业破产法》49 处体内交叉引用，全库累计 139 处唯一去重目标经证明全部真实存在且现行有效）。

### 2. 语义建模与证明映射

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《企业破产法》第109条、第110条 | 别除权优先受偿与不足额转普通债权 | `securedRecoveryFen`, `securedDeficiencyFen`, `collateralSurplusFen` | `secured_claim_split_conserved`, `collateral_value_split_conserved` |
| 《企业破产法》第43条第1–2款、第113条第1款 | 破产费用 → 共益债务 → 职工债权 → 社保与税款 → 普通破产债权的清偿顺位 | `waterfall`, `ClaimClasses`, `Distribution`, `liquidate` | `waterfall_conserved`, `waterfall_strict_priority`, `liquidate_conserved`, `liquidate_no_overpayment`, `liquidate_ordinary_paid_implies_senior_full`, `liquidate_tax_paid_implies_employee_full`, `liquidate_monotone_assets` |
| 《企业破产法》第43条第3款、第113条第2款 | 同一顺序按比例分配（向下取整到分） | `proRataFen`, `proRataAll` | `proRata_le_claim`, `proRata_monotone_claim`, `proRata_sum_le_div`, `proRata_total_le_pool`, `div_add_div_le_add_div` |
| 《企业破产法》第41条、第42条、第43条第1款 vs 第2款（及补丁） | “随时清偿”与“先行清偿破产费用”的到期先后依赖 | `ExpenseEvent`, `payAsYouGo`, `expensesByPriority` | `art43_pay_as_you_go_path_dependence`, `art43_patched_order_independent`, `art43_patched_fees_first` |
| 《企业破产法》第59条第3款、第61条第1款、第64条第1款（及补丁） | 一般决议双重门槛与债权额分子口径分裂 | `Voter`, `Art64AmountReading`, `art64Passes`, `art64PatchedPasses` | `art64_secured_voter_amount_divergence`, `art64_unsecured_only_ratio_le_one`, `art64_patched_ratio_le_one`, `art64_patched_agrees_when_no_secured`, `amountWhere_mono`, `amountWhere_congr` |
| 《企业破产法》第84条第2款 | 重整计划草案分组表决（出席人数过半 + 该组债权总额三分之二）与隐含出席门槛 | `art84GroupPasses` | `art84_fails_when_attendance_below_two_thirds`, `art84_unanimous_attendees_still_fail` |
| 《企业破产法》第82条第1款第2、3项、第84条第2款、第87条第2款第2项 | 职工债权与税款分别表决。未通过的组逐笔核验足额现金给付 | `PlanClaimClass`、`PlanClaim`、`PlanCreditor.toVoter`、`art87EmployeeTaxCondition` | `art87_employee_tax_none_iff`、`art87_employee_tax_pass_iff`、`art87_employee_tax_fail_iff`、`art87_employee_tax_no_claims`、`art87_employee_tax_one_fen`、`art87_employee_tax_no_offset`、`art87_employee_tax_one_vote_per_creditor` |
| 《企业破产法》第87条第2款第3项 | 普通债权清偿比例的清算底线，或普通债权组已通过 | `art84GroupPasses`, `liquidate`, `art87OrdinaryCondition` | `art87_none_iff`, `art87_dissenting_group_iff`, `art87_one_fen_boundary`, `art87_zero_liquidation_floor`, `art87_assenting_group` |
| 《企业破产法》第87条第2款第（一）（五）项 | 担保组表决或就特定财产逐笔足额并符合延期与担保权条件；跨顺位清偿 | `SecuredPlanRow`, `art87SecuredCondition`, `planPriorityOk`, `art87PriorityCondition` | `art87_secured_none_iff`, `art87_secured_dissent_value`, `art87_secured_assenting_group`, `art87_secured_one_fen_boundary`, `art87_priority_rejects_unfair`, `liquidate_respects_113_priority`, `art87_priority_accepts_liquidation`, `art87_priority_one_fen_boundary` |
| 《企业破产法》第113条第3款（及补丁） | 董事、监事和高级管理人员工资“按照平均工资计算”的字面替换与封顶补丁 | `execWageLiteralFen`, `execWagePriorityFen`, `execWageOrdinaryFen` | `art113_exec_wage_literal_exceeds_actual_debt`, `art113_exec_wage_concrete_supervisor`, `exec_wage_patched_le_actual`, `exec_wage_patched_split_conserved`, `exec_wage_patched_eq_literal_when_high`, `exec_wage_patched_monotone` |
| 《企业破产法》第31条、第32条（及政策备选） | 撤销权临界期以受理日为锚 | `withinAvoidanceWindow`, `withinAvoidanceWindowPatched` | `avoidance_window_antitone_in_acceptance`, `avoidance_lost_by_acceptance_delay`, `art31_window_concrete_acceptance_delay`, `avoidance_patched_independent_of_acceptance`, `avoidance_patched_covers_review_period` |

第87条第2款第2项的输入是两组完整名册及逐笔核定的债权类别、债权额和草案现金给付额（分）。同组同一债权人只占一个人数席位，各笔债权额合并计入该人的表决权重。空名册表示已核实该类无债权。重复的组内债权人编号、无债权记录的成员、错组或零额债权返回 `none`。第83条规定的其他社会保险费用不参与表决，模型拒绝将它们计入这两组。

未建模事项：第132条历史过渡规则、第82条第2款小额债权组与阶梯/延期/非现金清偿估值、第87条第2款第4项与第6项（出资人权益调整公平性、经营方案可行性）、各项中“公平补偿”“实质性损害”“公平对待”等需个案裁量的表述、第18条待履行合同的解除期限，以及一切需要人民法院个案裁量的事项。

---

## 六、劳动与人事争议司法解释增补（`CnLaw/Semantics/LaborDispute.lean`，第二阶段 v0.2 增量）

第一期试点之后新增 6 份劳动与人事争议司法解释及批复（共 96 条编号条文 + 1 份保留原分段的无条号批复），涵盖《劳动争议司法解释（一）》第 32 条第 1 款自 2025-09-01 废止的局部时效追溯与历史引用定位，以及《劳动争议司法解释（二）》第 18–20 条、事业单位全日制学历教育服务期批复（法释〔2026〕14 号）、《工伤保险行政案件规定》第 3 条的小范围规则模型（18 条公开定理）。完整语料来源、版本边界与核心规则说明见 [劳动与人事争议：司法解释增补](labor-judicial-interpretations.md)。

---

### 解释（二）第10条与《劳动合同法》第14条第2款第（三）项

解释（二）（法释〔2025〕12号，2025年9月1日起施行）已回应“哪些情形可以认定为连续订立二次”的问题。以下四项任一项须在同一劳动关系历史中具备全部事实条件。个案时际适用、期间计算、用工管理和诚信事实均须先核实。[最高法解释第10、21条](https://www.court.gov.cn/fabu/xiangqing/472691.html) · [仓内《劳动合同法》第14、97条](../corpus/labor_contract_law.md)

| 第10条 | 次数认定所需事实 | Lean 证明 |
|---|---|---|
| 第（一）项 | 双方协商延长，全部延长期间累计已满一年，延长期届满。模型接收累计时长核定后的整月数，恰满12个月即达标，不逐段舍去零月。 | `art10_negotiated_extension_iff` |
| 第（二）项 | 双方约定合同期满后自动续延，该续延期届满。此项没有一年门槛。 | `art10_automatic_extension` |
| 第（三）项 | 单位变换订约主体，劳动者非因本人原因仍在原工作场所、原工作岗位工作，原单位继续对其劳动管理，合同期限届满。 | `art10_changed_signatory_iff` |
| 第（四）项 | 已以其他违反诚信原则的规避行为再次订立劳动合同，该合同期限届满。规避行为由裁判者认定。 | `art10_other_recontracting_iff` |

`twoFixedTermsEstablished` 接收普通路径已证成的连续订立次数，以及本案可适用第10条时的事实记录。两类输入均限于本次续订所涉的连续用工链。对本法施行前已依法订立、2008年1月1日仍存续的合同，第97条第1款规定从施行后续订固定期限合同时开始计次。每份记录的届满状态只对该记录生效。普通次数达到二次，或至少一份记录独立满足整项条件，即满足次数门槛；多条不完整记录不能拼接或累加。`art10_two_terms_iff`、`art10_two_terms_false_iff` 覆盖成立及未证成两种结果，`art10_extension_boundary_examples` 核对11个月届满与12个月未届满并存的情形。

`mustSignOpenEndedWithArt10` 将次数接入第14条，区分劳动者提出续订、同意续订、提出固定期限与未提出亦未同意四种选择，并核验第39条及第40条第一、二项排除情形。`art10_joint_renewal_iff`、`art10_fixed_term_request_excluded`、`art10_consent_readings` 和 `art10_renewal_example` 对应款首例外及句末两种历史解读。`art10_ordinary_count_compatible` 证明在原入口可表达的事实范围内结果一致。输出仅针对本项，其他订立依据须分别审查。[劳动合同模型](../CnLaw/Semantics/LaborContract.lean) · [公理审计](../CnLaw/AxiomAudit.lean)

---

## 七、民法典配套及相关司法解释增补（`CnLaw/Semantics/CivilProcedureAndCompensation.lean`，第二阶段 v0.2 增量）

在继承编既有基础上新增 26 件民法典配套及相关民事司法解释与规定（以官方正式版本及修正重刊文本固定 SHA-256，纳入 `all_resolved_refs_sound` 全库跨条文引用验证与 `CnLaw/Semantics/CivilProcedureAndCompensation.lean` 边界核验模块，含 31 条公开定理），覆盖民法典时间效力与建工/道交/人身损害过渡边界、建工价款与动产价款超级优先权登记顺位、交通事故实际受偿上限与追偿及人身损害赔偿年限边界。完整 26 件语料清单、版本边界与规则说明见 [民法典配套及相关司法解释](civil-judicial-interpretations.md)。

《担保制度解释》（法释〔2020〕28号，2021-01-01 施行）第 57 条第 1、3 款在同一动产和同一在先浮动抵押权的限定场景下有如下映射。

| 条款 | 可执行规则 | 全称证明 |
|---|---|---|
| 第 1 款第 1–3 项 | `listedPriceClaimant` 区分出卖人抵押或保留所有权、价款融资抵押和融资租赁出租人。`art57FloatingPriority` 核对交易类型、担保合同目的、动产身份、在先浮动抵押及登记期限。 | `art57_listed_forms`、`art57_floating_priority_iff`、`art57_registration_boundary` |
| 第 3 款 | `art57ClaimOrder` 对两项在上述场景中均具备优先资格的请求比较登记顺序。任一缺少资格、登记先后不明或时间相同，模型均不给出严格先后。 | `art57_qualified_key_iff`、`art57_claim_order_iff`、`art57_no_strict_order_iff` |

调用方须核实交易事实与登记记录，按适用的期间规则认定交付后登记所处的期限日及截止时点。期限日与登记先后分别输入，同一日可以分出先后。本次核验限于第 1 款主张及其与第 3 款的衔接。

---

## 八、《劳动合同法》试用期工资底线增补（`CnLaw/Semantics/LaborContract.lean`，第二阶段 v0.2 增量）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《劳动合同法》第20条 + 《实施条例》第15条 | 试用期工资底线（第20条窄域/宽域解读与《实施条例》第15条对比、“或者”就低/就高分裂、无相同岗位 `Option Nat` 退化及精确向上取整到分补丁） | `ceilEightyPercentFen`, `ProbationWageRegime`, `probationWageFloorFen`, `probationWagePatchedFen` | `probation_wage_no_same_post`, `probation_wage_legacy_agrees_when_div5`, `probation_wage_impl_le_statute`, `probation_wage_hierarchy_downgrade`, `probation_wage_hierarchy_downgrade_max`, `probation_wage_min_le_max`, `probation_wage_or_ambiguity_impl`, `probation_wage_or_ambiguity_statute`, `probation_wage_or_ambiguity_concrete`, `probation_wage_patched_exact_bounds_and_minimal`, `probation_wage_patched_monotone` |

未建模事项：集体合同工资标准、本单位岗位可比性事实认定、用人单位注册地与合同履行地最低工资选择规则（《实施条例》第14条），以及方案 A 下同岗最低档 80% 高于转正约定工资时的后续薪资协商调整。

---

## 九、《中华人民共和国公司法》（2023 修订）骨架与语义映射（`CnLaw/Semantics/CompanyLaw.lean`，第二阶段 v0.2 增量）

[公司资本、股份回购和破产重整六项条件](https://github.com/lean-cn-law/lean-cn-law/blob/main/docs/commercial-rules.md)

### 1. 语料骨架与交叉引用验证

| 官方文本文件 | `lexifina/china-law` 对应路径 | Lean 4 骨架模块 | 条文数 | 款数 | 编号连续性定理 |
|---|---|---|---:|---:|---|
| [`corpus/company_law.md`](../corpus/company_law.md) | `法律/公司法` | `CnLaw.Generated.CompanyLaw` | 266 | 490 | `company_law_numbering_ok` |

- `all_resolved_refs_sound`（在既有 274 处基础上新增《公司法》84 处法内交叉引用及《生态环境侵权司法解释》第 14 条指向《公司法》第 21 条的 1 处跨法引用，全库累计 **359 处**唯一去重目标经证明全部真实存在且现行有效，另有 1 处已废止历史引用及 329 处《民法典》跨编外部引用）。

### 2. 语义建模与证明映射（共 55 条公开语义定理 + 2 条骨架定理）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《公司法》第214条第3款 | 法定公积金转增注册资本 25% 留存底线与任意有限轮次抗分拆 | `reserveConversionValid`, `reserveConversionRoundsValid` | `art214_conversion_equity_conserved`, `art214_max_conversion_bound`, `art214_splitting_cannot_exceed_single_round`, `art214_arbitrary_rounds_cannot_exceed_single_round`, `art214_arbitrary_rounds_equity_conserved` |
| 《公司法》第142条第3款、第213条 | 无面额股计入注册资本二分之一底线与资本公积金守恒 | `noParSplitValid`, `noParCapitalReserve` | `art142_no_par_conserved` |
| 《公司法》第236条第2款、第237条 | 非破产清算分配顺位守恒、全额先偿与资不抵债转破产分流 | `LiquidationClaims`, `LiquidationDist`, `art237MustApplyBankruptcy`, `liquidateCompany` | `art236_liquidation_conserved`, `art236_shareholders_paid_implies_all_creditors_full`, `art236_solvent_liquidation_full_payment`, `art237_insolvent_leaves_zero_for_shareholders` |
| 《公司法》第265条第（二）项（对照 2018 年第216条及补丁） | “控股股东”严格字面模型在 50% 处的漏空与单调补丁 | `isControllingLiteral`, `isControlling2018`, `isControllingPatched` | `art265_exact_half_excluded`, `art265_non_monotone_at_half`, `art265_2018_had_no_half_gap`, `art265_patched_monotone`, `art265_patched_exact_half_semantics`, `art265_patched_agrees_away_from_half` |
| 《公司法》第252条（及政策备选补丁） | 虚假出资/未按期出资法定罚款区间潜在倒挂（精确交叉相乘与按分上下取整） | `art252OrdinaryFineValid`, `art252SeriousFineValid`, `art252SeriousMinCeilFen`, `art252SeriousMaxFloorFen`, `art252SeriousFinePatchedValid` | `art252_discrete_bounds_iff`, `art252_disjoint_penalty_inversion`, `art252_ceiling_inversion`, `art252_concrete_inversion`, `art252_patched_no_inversion`, `art252_patched_nonempty`, `art252_patched_iff_original_above_4m` |
| 《公司法》第115条第1款、第159条第2款（排期模型观察，未计入缺陷表） | 临时股东会 15 日最短通知与 20 日名册冻结期排期窗口重叠及可兼容路径 | `MeetingKind`, `minNoticeDays`, `noticeValid`, `inRegisterFreezeLiteral`, `inRegisterFreezePatched` | `art159_egm_15day_overlaps_freeze_window`, `art159_egm_20day_notice_avoids_overlap`, `art159_concrete_scheduling_contrast`, `art159_patched_no_overlap_before_notice` |
| 《公司法》第52条第2款、第66条第3款（及最大余数法补缴规则） | 失权股权减资表决权条件僵局、有效分母守恒与按分最大余数法逐户/总额守恒 | `llcSpecialResolutionLiteral`, `llcSpecialResolutionPatched`, `backfillNumerator`, `backfillFloorFen`, `maxRem`, `countPosRem`, `bumpFirstEq`, `applyBumps`, `backfillExactFen` | `art52_art66_reduction_deadlock_if_unadjusted`, `art52_art66_concrete_deadlock`, `art52_art66_patched_unanimous_passes`, `art52_backfill_empty_others_impossible`, `art52_raw_ratio_shortfall`, `art52_renormalized_rational_conserved`, `art52_floor_sum_le_forfeited`, `art52_exact_fen_conserved`, `art52_exact_fen_pointwise_bracket`, `art52_exact_fen_zero_weight_pays_zero`, `art52_backfill_concrete` |
| 《公司法》第15条第3款（联动《担保制度解释》第10条及补丁） | 特定全员回避场景（含 `.guaranteedControllerControlsAll`）内部决议空集与一人股份公司空白 | `art15GuaranteePasses`, `GuaranteeCompanyProfile`, `securityInterpArt10BarsProceduralDefense`, `art15GuaranteePatched` | `art15_empty_eligible_impossible`, `art15_security_interp_gap_for_one_person_jsc`, `art15_patched_unblocks_empty_set`, `art15_patched_agrees_when_eligible_pos` |
| 《公司法》第152条第1款 | 授权资本制“三年内 50%”普通股股本数量占比（静态累计 vs 假设动态滚雪球及全称超限拒否边界） | `authCapStaticValid`, `applyDynamicTranches` | `art152_dynamic_two_tranches_dilutes_below_half`, `art152_dynamic_tranches_some_eq`, `art152_dynamic_tranches_append`, `art152_dynamic_tranches_none_iff`, `art152_static_preserves_two_thirds_share_ratio` |
| 《公司法》第116条第2–3款、第103条、第104条 | 限定前提下股份公司股东会无最低出席门槛 vs 成立大会过半出席门槛 | `jscResolutionPasses`, `foundingMeetingPasses` | `art116_zero_quorum_single_share_passes`, `art103_founding_meeting_exceeds_quarter` |
| 《公司法》第116条第3款、第146条第1款 | 减资可能影响单一类别股权利时，两场会议分别以出席表决权计算三分之二门槛 | `MeetingVotes`, `art146CapitalReductionVote` | `art146_none_iff`, `art146_pass_iff`, `art146_fail_iff`, `art146_minimum_yes`, `art146_one_vote_boundary`, `art146_pooling_counterexample` |

第146条模型取同一议案的两份计票记录。调用者先确认恰有一个类别的权利可能受影响，并按本次议案适用的票权核定每场会议的可行使总数、出席数、赞成数。公司自持股份不计入，差异表决权按实际权数计。任一记录缺失、赞成数超过出席数或出席数超过可行使总数，返回 `none`。记录齐全且自洽时，零出席表决权或任一场不足三分之二返回 `some false`。模型仅判断这两项法定票数门槛，会议召集、通知和章程附加条件另行核实。

未建模事项：第 266 条第 2 款存量公司五年出资期限过渡安排（由国务院另行规定）、第 144–146 条类别股精细组合表决、上市证券监管细则以及一切需要公司登记机关或人民法院个案裁量的开放纹理条款（103 条）。

---

## 十、《中华人民共和国刑法》（第一编 总则）骨架与第 69 条映射（`CnLaw/Semantics/CriminalLaw.lean`，第二阶段 v0.2 增量）

### 1. 语料骨架与增设条号定位

| 官方文本文件 | `lexifina/china-law` 对应路径 | Lean 4 骨架模块 | 条号数 | 款数 | 编号连续性定理 |
|---|---|---|---:|---:|---|
| [`corpus/criminal_law_general.md`](../corpus/criminal_law_general.md)（[官方刊本](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html)） | `法律/刑法` | `CnLaw.Generated.CriminalLawGeneral` | 103 | 169 | `criminal_law_general_numbering_ok` |

- 第一编（2023 年修正本）共含 103 个官方条号（第 1 至 101 条以及增设的第 17 条之一、第 37 条之一），增设条号存储于 `Sec`（`articleNo` + `articleSuffix`，节编号如 `criminal_law_general#art17_1`）并经 `Sec.articleId` 投影为内核 `ArticleId`（`base` + `suffix`）；`CnLaw.Generated.criminal_law_general_numbering_ok` 与 `criminal_law_general_increasing_ok` 核验条序，生成器另通过 `check_criminal_general_inventory` 逐项比对全部 103 个条号。
- `all_resolved_refs_sound`（在既有 359 处基础上新增《刑法》总则 16 处体内交叉引用，截至该增量累计 **375 处**唯一去重目标经证明全部真实存在且现行有效；另有 1 处历史废止定位与 330 处外部引用——其中《民法典》329 处、《刑法》第 37 条之一第 2 款指向分则第 313 条 1 处）。引用统计仅涵盖提取器识别的写法，例如第 12 条的章、节引用和第 17 条的“前三款”尚未展开。

### 2. 语义建模与证明映射（共 21 条公开语义定理 + 2 条骨架定理）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《刑法》第69条第1款（结合第45条、第99条） | 同次判决数项普通有期徒刑的执行刑期闭区间（35 年分档上限与软件实现回归反例） | `SentenceRange`, `art69CapMonths`, `art69FixedTermRange` | `art69_supported_iff`, `art69_range_spec`, `art69_range_nonempty`, `art69_range_perm`, `art69_35_year_boundary`, `art69_pairwise_cap_loses_total` |
| 《刑法》第87条、第89条 | 追诉期限按法定最高刑分档、起算点（犯罪日 / 行为终了日）与“期限以内又犯罪”的重新起算（含最高检核准外部输入与制度性阶梯） | `StatutoryMax`, `art87LimitYears`, `CalendarSpan`, `art87AllowsProsecution`, `art89StartDate`, `art89InterruptionAnchor`, `art89Deadline`, `crimeChain` | `art87_limit_none_iff`, `art87_limit_boundaries`, `art87_allows_none_iff`, `art87_within_limit_allows`, `art87_expired_fixed_term_rejected`, `art87_expired_life_death_depends_spp`, `art89_start_none_iff`, `art89_start_spec`, `art89_anchor_ge_start`, `art89_anchor_perm`, `art89_reset_at_deadline_inclusive`, `art89_no_reset_one_day_later`, `art89_anchor_chain`, `art89_deadline_chain`, `art89_deadline_unbounded` |

第 12、17、17 条之一及第 88 条的适用见 [CriminalApplicability.lean](../CnLaw/Semantics/CriminalApplicability.lean)。采用修正案（十二）后的总则文本，刑事责任年龄输入为行为时依法认定的周岁。第 17 条采用自 2021 年 3 月 1 日施行的文本。逐档证明覆盖 12、14、16、18 周岁边界，包括最低年龄档的行为、结果、情节和最高检核准四项条件，未成年人的从宽、监护人管教和依法必要时的专门矫治教育，以及第 17 条之一对已满 75 周岁故意与过失犯罪不同的从宽强度。[刑法全文](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html)

`assessLimitation` 以第 89 条核定的起算日和后罪日期为输入，按控告当日与评估当日分别计算期限。第 88 条两款分别检验依法立案侦查或法院受理后经认定的逃避行为、被害人期限内控告且法定机关应立案而不立案。第 1 款机关包括国家安全机关，第 2 款列举法院、检察院、公安机关。受理的合法性、持续逃避的事实和按日历核定的期限跨度由外部确认。跨日事件按日期排序，同日才比较日内先后。第 87 条现有分档接受有期徒刑、无期徒刑或死刑的法定最高刑。

第 12 条的施行日为 1997 年 10 月 1 日。行为发生在中华人民共和国成立以后、该日以前时，`temporalRule` 核验旧法不入罪、新法出罪、追诉时效及新旧法轻重；施行前已依当时法律生效的判决继续有效。比较具体行为适用的法定刑幅度，先比最高刑，相同再比最低刑。对法释〔1997〕5 号第一条指定的过渡案件，`extraordinaryGround` 依 1979 年刑法第 77 条分别记录有权机关的强制措施和在后的逃避行为。只有措施且没有逃避的案件不触发该条。依法成立的及时控告单独就能满足现行第 88 条第 2 款的情形，在旧法下得出不同结果。[法释〔1997〕12 号](https://lawdb.cncourt.org/show.php?fid=29455) · [法释〔1997〕5 号](https://jiwei.yantai.gov.cn/art/2015/11/28/art_5737_151619.html) · [1979 年刑法第 77 条](https://www.spp.gov.cn/spp/zdgz/201507/t20150709_101031.shtml)

第 69 条的异种组合见 [CriminalPenaltyCombination.lean](../CnLaw/Semantics/CriminalPenaltyCombination.lean)。同次判决的单罪宣告刑经校验后，死刑、无期徒刑依次吸收较轻主刑；同种拘役或管制的上限为 12 或 36 个月，有期徒刑沿用 35 年分档。数罪分处有期徒刑和拘役时执行有期徒刑，两者中任一与管制并存均先执行羁束刑再执行管制。同种附加刑归组执行，异种分别执行，每项裁判保留原记录供核对。模型给出执行区间与顺序，法院选择区间内刑期，财产刑的实际金额或标的按具体裁判与执行规则确定。[刑法第 33–35、38、42、45、69 条](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html) · [吸收原则的裁判实例](https://www.ccdi.gov.cn/toutiaon/201911/t20191127_96370.html)

## 民法典专题：债款催收与撤销权期限

设同一人有两项独立权利。2021 年 3 月 11 日，其已经知道一项到期债权受到损害及谁是义务人，同时也在另一笔当日订立的交易中知道受欺诈。2022 年 3 月 10 日，他就第一笔债权向债务人依法催收，另笔交易一直未向法院或仲裁机构申请撤销，也未放弃撤销权。

| 2024 年 3 月 12 日首次提出请求 | 法条及结论 |
|---|---|
| 普通债权 | 第 188、195 条。原三年期间的最后一日为 2024 年 3 月 11 日。及时催收后，自催收时重新计算，最后一日为 2025 年 3 月 10 日。 |
| 受欺诈交易的撤销请求 | 第 148、152、199 条。知道撤销事由后的一年于 2022 年 3 月 11 日届满，当天向有权机构请求仍然及时。单独催收债权不构成撤销请求。存续期间经过后撤销权消灭。 |

普通诉讼时效届满后，义务人可提出抗辩，法院不得主动适用；届满后同意履行不得再以时效届满抗辩，已自愿履行不得据此请求返还（第 192、193 条）。本例适用三年普通时效，无中止及特殊延长。模型同时检验第 152 条的九十日、胁迫终止后一年、知道事由后放弃及自行为发生起五年的上限，总则编司法解释第 35 条明确，三年普通时效可以中止、中断，二十年期间不适用中止、中断，因而即使催收有效也要核对二十年上限。公历期间按第 200–204 条核定最后一日。[2021 年 1 月 1 日施行的民法典](https://www.court.gov.cn/zixun/xiangqing/233181.html) · [总则编司法解释第 35 条，2022 年 3 月 1 日施行](../corpus/civil_code_general_interp.md) · [模型与逐日边界证明](../CnLaw/Semantics/CivilTimeLimits.lean)

## 十一、《民法典》合同编骨架与定金语义映射（第二阶段 v0.2 增量）

### 1. 语料骨架

[`corpus/civil_code_contracts.md`](../corpus/civil_code_contracts.md) 对应 `lexifina/china-law` 的 `法律/民法典` 与骨架模块 `CnLaw.Generated.CivilCodeContracts`，收录第463—988条共526条、727款、101项。条号连续性由 `civil_code_contracts_numbering_ok` 证明。跨编条号按其所属编分流。总则编入库后，指向总则的条号也可在库内逐一核验。全部 526 个条号与 727 款均进入内核骨架。

### 2. 语义与证明（`CnLaw/Semantics/ContractDeposit.lean`）

金额输入单位为分；`FifthFen` 返回值单位为五分之一分。后缀用于保留20%上限的精确值，不规定不足一分的结算方式。

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《民法典》第586条第1、2款 | 实交额与20%上限；超额部分不具定金效力 | `effectiveDepositFifthFen`, `excessFifthFen` | `deposit_split_conserved`, `effective_deposit_bounds`, `effective_deposit_below_cap`, `effective_deposit_saturated`, `effective_deposit_monotone`, `effective_deposit_zero_delivery` |
| 《民法典》第586条第2款 | 实交额高于约定、上限前后各一分及不足一分的精确边界 | `effectiveDepositFifthFen`, `excessFifthFen` | `actual_delivery_changes_agreed_amount`, `deposit_cap_one_cent_boundaries`, `deposit_fractional_cent_preserved` |
| 《民法典》第587条 | 收受方违约时有效定金的双倍返还：本金加同额罚则 | `receiverDefaultReturnFifthFen` | `receiver_return_principal_split`, `excess_not_doubled` |
| 《民法典》第588条第2款 | 定金不足以弥补损失时仅补差额；净救济不含本金 | `depositNetReliefFifthFen` | `deposit_net_relief_eq_max`, `deposit_net_relief_when_loss_covered`, `deposit_net_relief_when_loss_exceeds` |
| 《民法典》第588条第1款（违约金可支持数额依第585条外部确定） | 违约金与定金救济择一，比较时分离本金 | `RemedyChoice`, `chosenNetReliefFifthFen` | `remedy_choice_no_stacking`, `liquidated_damages_choice`, `relief_comparison_excludes_principal` |

**适用边界**：[《民法典》正式文本](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html)第 588 条第 1 款的选择以双方同时约定违约金与定金、一方违约后对方作出选择为前提；第 2 款的差额赔偿须由对方请求，损失金额由外部审查确定。以上17条定理是算术与选择结构证明，前提为有效主合同、普通违约定金性质及整体适用罚则已依法确认。未建模特殊定金、一般部分履行、双方均有根本违约、不可抗力、损失认定、违约金调整及超额款的返还依据。[最高人民法院合同编通则解释第67—68条](https://www.court.gov.cn/zixun/xiangqing/419382.html)仅作为法律适用边界参照。本专题不注册新的 `SEMANTIC_FAULTS`。

## 十二、《民法典》第560—561条清偿抵充映射（第二阶段 v0.2 增量）

本专题复用 [`corpus/civil_code_contracts.md`](../corpus/civil_code_contracts.md)，不增加语料或缺陷记录。普通自愿还款的法律适用、约定与指定的效力，以及合法债务余额由外部确定。第560条的两债模型与第561条的单债模型独立，不宣称存在已经验证的全场景组合算法。

### 1. 单笔债务的费用、利息、本金（`CnLaw/Semantics/ContractPayment.lean`）

`DebtAmounts` 各字段及 `allocate`、`remaining`、`unappliedFen` 的输入输出均以整数分计。法定入口 `statutoryAllocation` 要求给付为正且不足额，且已确认普通还款、各项均为依法应付余额、当事人没有另行约定。这两个全称定理刻画接受与拒绝条件：`statutoryAllocation_iff`、`statutoryAllocation_none_iff`。未抵充付款的返还或其他用途另行判断。

| 法定条款项 | 规范主题与边界 | Lean 4 建模符号 | 证明定理 |
|---|---|---|---|
| 第561条第（一）至（三）项 | 抵充总额、各项上界及付款/债务守恒 | `DebtAmounts.totalFen`, `allocate`, `remaining`, `unappliedFen` | `allocation_total`, `allocation_bounds`, `component_conservation`, `payment_conservation`, `remaining_total` |
| 第561条第（一）至（三）项 | 前项未足额时后项不得先抵充；本金开始减少的条件 | `allocate` | `fees_before_interest_and_principal`, `interest_before_principal`, `principal_payment_iff` |
| 第561条的固定余额算术性质 | 付款增加不降低抵充额、不增加剩余债务 | `allocate`, `remaining` | `allocation_monotone`, `remaining_antitone` |
| 第561条的静态多次付款性质 | 两次之间没有新增本息、费用或余额调整时，分次和合并结果一致 | `allocate`, `remaining`, `unappliedFen` | `remaining_after_split_payment`, `allocation_after_split_payment`, `unapplied_after_split_payment` |
| 第561条的计算边界 | 零付款、全额付款、1000元还款本金减700元、各顺位前后一分及多付一分 | `allocate`, `remaining`, `unappliedFen` | `zero_payment`, `full_payment`, `payment_example`, `priority_one_cent_boundaries`, `payoff_one_cent_boundary` |


### 2. 两笔同种债务的选择与精确比例（`CnLaw/Semantics/ContractDebtAllocation.lean`）

`PriorityKey` 是已确认的相对顺位：较小的 `securityOrder` 表示更缺乏担保，较小的 `burdenOrder` 表示负担更重，较小的 `dueOrder` 表示到期更早，不能用任意编号替代同顺位。法定分支仅覆盖两债均到期；合法指定还须不超过被指定债务余额。两笔余额均须为正，任一笔余额为零则交回判断。面向正数且不足额给付的法定入口为 `allocationFor`，由 `allocationFor_supported_iff` 刻画全部接受条件；不符合前提时返回 `none`（待判断），包括指定超额时的整次请求。底层 `allocate` 只核验已经选定顺序后的算术。

金额输出为 `firstNum / denominator`、`secondNum / denominator` 分，另以 `unappliedFen` 记录底层记账运算中多于两债总额的付款。足额及超额给付不触发第560条的法定顺位。分母已证明恒正，零债务余额退化为分母1；不做浮点计算或分以下舍入。

| 法定条款项 | 规范主题与边界 | Lean 4 建模符号 | 证明定理 |
|---|---|---|---|
| 第560条第1款 | 其他约定、未确认适用事实或顺位交回判断；合法指定优先；指定超额不自动跨债 | `Instruction`, `route`, `allocationFor` | `agreement_requires_review`, `unconfirmed_case_requires_review`, `unconfirmed_statutory_order_requires_review`, `designation_overrides_statutory_order`, `designation_excess_requires_review` |
| 第560条第2款 | 已到期两债依担保、负担、到期先后比较；相等时比例分配 | `PriorityKey`, `statutoryOrder`, `route` | `less_security_first`, `heavier_burden_first`, `earlier_due_first`, `equal_priority_is_proportional`, `confirmed_statutory_route` |
| 第560条的金额性质 | 正分母、零余额、两债冲减和付款总额守恒、不超过各债余额 | `ExactAllocation`, `allocate` | `allocation_denominator_positive`, `zero_balances_leave_payment_unapplied`, `allocation_conserved`, `payment_accounted_for`, `allocation_no_overpayment` |
| 第560条第2款的固定顺位性质 | 优先债未清完后债不得获偿；增加付款不降低各笔精确冲减额 | `allocate` | `first_priority_not_bypassed`, `second_priority_not_bypassed`, `allocation_monotone_payment` |
| 第560条第2款的同顺位比例 | 保持债务比例；交换债务位置仅交换输出 | `allocate` | `proportional_swap`, `proportional_ratio` |
| 第560条的边界算例 | 6000/4000元付3000元；1分按1:2；比较层级、合法指定与待判断 | `statutoryOrder`, `allocate`, `allocationFor` | `proportional_ordinary_example`, `fractional_fen_preserved`, `priority_dimension_examples`, `designation_and_review_examples` |

以上两模块共45条新增公开定理，均登记于 `CnLaw/AxiomAudit.lean`。分次付款性质只涉及第561条的静态单债余额，未延伸为第560条在顺位变化时的结果不变性。[合同编通则解释第56条](https://www.court.gov.cn/zixun/xiangqing/419382.html)仅作适用边界来源；未自动建模抵销、未到期债务的完整排序或强制执行规则，也不新增 `SEMANTIC_FAULTS`。

## 《民法典》物权编骨架与第278条表决门槛

### 1. 语料与现行法依据

[`corpus/civil_code_property.md`](../corpus/civil_code_property.md) 通过规定的获取脚本从 LawRefBook/Laws 镜像收录，保留第205—462条正文，共258条、333款、97项。对应 `法律/民法典`、`CnLaw.Generated.CivilCodeProperty`；`civil_code_property_numbering_ok` 与 `civil_code_property_increasing_ok` 核验条号连续及严格递增。物权编81条开放纹理仅作标记。

依据[官方《民法典》](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html)及已收录的[建筑物区分所有权司法解释第7—9条](../corpus/condominium_ownership_interp.md)，第7条说明第278条第1款第（九）项的其他重大事项。第8、9条分别对应面积、人数输入：面积可按登记簿记载计算，未登记时暂按实测，未实测时暂按合同面积；建设单位未售或已售未交付部分、同一买受人拥有多个专有部分等依法合并计数。事项分类及这些事实由外部确认。

### 2. 数量模型与21条语义定理（`CnLaw/Semantics/OwnersVoting.lean`）

`Measure` 保存总量、有效参与量、同意量；`Ballot` 同时保存面积与人数。面积三项分别是全体、参与、同意业主的专有部分面积之和，采用同一个精确整数单位，不另加共有部分面积。两个维度的数字有效性要求总量正且同意量≤参与量≤总量；这些检查不代替外部确认两个维度来自同一群业主及其有效表决。`numericalResult` 对无效数字输入返回 `none`；`some true` / `some false` 仅表示数量门槛满足 / 不满足。参与比例用 `2 × 总量 ≤ 3 × 参与量`，普通同意用 `参与量 < 2 × 同意量`，较高同意用 `3 × 参与量 ≤ 4 × 同意量`，不以整数除法或浮点舍入改变边界。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第278条第1款第（六）至（八）项采用较高同意门槛，其余普通 | `Matter`, `Matter.consentKind` | `enhanced_matters_iff` |
| 第278条第2款两层双指标及数字输入有效性 | `numericalResult`, `MeetsThresholds` | `numerical_result_true_iff`, `numerical_result_false_iff`, `numerical_result_none_iff`, `invalid_input_returns_none`, `invalid_input_examples`, `acceptance_requires_both_quorums` |
| 总量正且参与达标时，参与分母必为正 | `Measure.Valid`, `Measure.HasQuorum` | `quorum_requires_positive_participation` |
| 第2款三分之二、四分之三含等号，过半不含等号 | `HasQuorum`, `OrdinaryConsent`, `EnhancedConsent` | `quorum_includes_two_thirds`, `ordinary_excludes_one_half`, `enhanced_includes_three_quarters`, `consent_boundary_examples`, `participation_boundary_examples` |
| 较高门槛蕴含普通门槛；固定参与者增加同意不会丧失达标 | `MeetsThresholds` | `enhanced_consent_implies_ordinary`, `enhanced_thresholds_imply_ordinary`, `approvals_monotone` |
| 第1款第（五）、（六）项：120名等面积业主、80参与、45同意时，使用与筹集资金数量结论不同 | `uniformBallot`, `numericalResult` | `use_and_raise_funds_differ` |
| 以全体替代参与者作为同意分母的实现错误 | `MeetsThresholds` | `total_denominator_rejects_eligible_votes` |
| 遗漏任一面积或人数条件的实现错误 | `numericalResult` | `owners_only_check_is_insufficient`, `area_only_check_is_insufficient` |
| 同意不变、参与者增加可能降低同意比例；属于制度效果 | `uniformBallot`, `numericalResult` | `increased_participation_can_change_result` |

**法律边界：**业主资格、去重、面积来源、表决范围、代理和票效力、有效参与（不等于通知送达）、事项分类、程序、地方规定与少数业主权利均由外部法律适用和事实认定确认。未确认时，不能调用算术模型推断决议效力。第279条有利害关系业主一致同意、第281条第2款紧急维修程序不在本模型范围内；第280条第2款撤销权仍须独立审查。[最高法2026年12月4日第二批涉物业纠纷典型案例五](https://www.court.gov.cn/zixun/xiangqing/519391.html)说明多数决定仍可能侵害少数业主权益，不是修改比例的新司法解释。本次核对未发现改变上述比例的已公布修订；未主张不存在未来修订。本专题核验现行规则实现，不新增 `SEMANTIC_FAULTS` 或修法草案，既有缺陷表保持不变。

## 专项附加扣除年度申报边界校正

| 法定条款 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|
| [国家税务总局公告2022年第7号](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5196775/content.html) 第三条第（一）、（七）项；[2023年第14号公告](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5213592/content.html) 第一、八条 | `ChildDeduction`, `ChildDeduction.annualFen` | `child_deduction_exact`, `child_deduction_annual_bound`, `child_deduction_partial_year_example` |
| 2023年第14号公告第二、八条 | `elderlyMonthlyCapFen`, `SpecialAdditionalDeductions.valid` | `shared_elderly_valid_cap`, `only_child_elderly_valid_fixed`, `shared_elderly_boundary_example` |

模型仅计算2023年起的个人年度申报金额，调用方仍须核定实际符合条件的月份、身份与家庭分摊（包括同一子女不重复申报、父母分配比例、共同赡养人合计额度），以及其他项目的跨年累计期限。本次修正不改变官方语料骨架，不新增立法缺陷。

---

## 《民间借贷司法解释》（2020 第二次修正）第 24–29 条映射（`CnLaw/Semantics/PrivateLending.lean`，第二阶段 v0.2 增量）

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理（区分反空洞锚与规格刻画） |
|---|---|---|---|
| 《民间借贷司法解释》第24条 | 借期内未约定利息的，法院不支持付息请求。付息合意经解释仍不明时，双方均为自然人的，作同样处理；其余情形由法院结合合同和交易事实确定。已约定付息、只是计息单位或利率数额待查的，须另行认定。 | `RateAgreement`、`termInterest` | `termInterest_evidence_iff`、`termInterest_agreed_600` |
| 《民间借贷司法解释》第25条第1款 | 借期内 4 倍一年期 LPR 利率保护上限（万分率 bps 精确建模） | `bpsScale`, `lprCapBps`, `art25ProtectedRateBps` | 规格刻画：`art25_protected_le_bounds`, `art25_protected_eq_agreed_iff` |
| 《民间借贷司法解释》第26条 | 预先扣除利息（“砍头息”）实付本金还原（`Option Nat` 防御边界）与卡线 4 倍 LPR 精确交叉相乘超限 | `art26ActualPrincipalFen` | **反空洞锚**：`art26_pre_deduction_exceeds_four_lpr_cap`, `art26_art29_concrete_anchor`；规格刻画：`art26_actual_principal_some_iff`, `art26_actual_principal_none_of_ge` |
| 《民间借贷司法解释》第27条第1款、第2款 | 等长周期复利滚算与最初本金全程 4 倍 LPR 单利总封顶双约束（同分母精确分子与 `periods ≥ 2` 归纳） | `compoundAmountNum`, `simpleCapAmountNum`, `art27SupportedAmountNum` | **反空洞锚**：`art27_compound_strictly_exceeds_simple_cap`, `art27_two_period_concrete_100k`；规格刻画：`art27_single_period_no_gap`, `art27_supported_le_simple_cap` |
| 《民间借贷司法解释》第28条 | 自逾期还款之日起审查出借人的请求。约定了正的逾期利率时，模型转入第一款，须另行核对合同成立时四倍一年期 LPR 的上限；第二款在逾期利率未约定或约定不明时，区分参照逾期首日一年期 LPR 和沿用受保护的借期内利率。 | `overdueInterest`、`overdueInterestAt` | `overdueInterest_statutory_iff`、`overdueInterestAt_after_default`、`overdueInterest_agreement_regressions` |
| 《民间借贷司法解释》第29条 | 逾期利率、违约金与其他费用（`Option Nat` 可选约定项）并存的 4 倍 LPR 总封顶 | `art29ProtectedTotalBps` | **反空洞锚**：`art26_art29_concrete_anchor`；规格刻画：`art29_none_components`, `art29_total_capped_at_four_lpr`, `art29_monotone` |

先核实补充协议，解释借期内和逾期各自的约定。模型将明确仅限借期内的免息条款与逾期免息条款分别处理。若无逾期付息约定，前者仍允许出借人自逾期首日起主张参照当日一年期 LPR 的违约责任；明确约定逾期利率为零的，逾期利息按该约定免除。东阿法院的案例报道中，借条未载利息，文末法官提示另谈及约定无息借款；该提示供理解实务口径，现行利率依据见第二十八条。[《民法典》第676、680条](../corpus/civil_code_contracts.md) · [最高法公布的第24、28条](https://www.court.gov.cn/zixun/xiangqing/282621.html) · [东阿法院案例说明](https://www.sdcourt.gov.cn/lcdafy/370795/370801/44565375/index.html)

若经解释仍不能确定是否约定借期内付息，且没有可确定的逾期付息约定，已确认双方均为自然人时，模型参照逾期首日一年期 LPR。至少一方不是自然人，或身份待查时，先查明事实。若已明确约定借期内或逾期付息，只是不清楚说的是月利率还是年利率，则相应利率仍待认定。借期内正利率已查明、而逾期利率未约定或经解释仍不明时，沿用受合同成立时四倍一年期 LPR 限制的借期内利率。`overdueInterestAt` 分别按合同成立日和逾期首日查询报价，后续观察日只用于判断是否已经逾期。模型输出利率依据和起算日，金额还取决于本金和期间。[最高法网站《法答网精选答问》第三批问题一](https://www.court.gov.cn/zixun/xiangqing/428772.html) · [法答网关于逾期利率取值日的答疑（转载，问题 C2024120300095）](https://www.thepaper.cn/newsDetail_forward_33699075)

长乐区法院（2022）闽0112民初2930号案中，两名自然人的欠条记载利息万分之十三，却未写明按日、月还是年计算。单凭欠条，`termInterestWithFinding` 和 `overdueInterestAtWithFinding` 均将该利率转交认定。法院将该约定认定为不明，对借期内利息请求不予支持。双方也没有约定逾期利率，法院依第二十八条第二款第一项自2022年7月2日起按年利率3.70%计付逾期利息。单独录入法院关于借期内利率的认定即可复核这两个结果。最高法2024年答疑指出，对自然人已经约定付息、只是计息单位不清的，可按交易习惯等证据认定利率。若查明了年利率，模型对其适用第二十五条上限。[长乐区法院一审判决（转载）](https://zh.wikisource.org/wiki/张某文与李某玉民间借贷纠纷一审民事判决书) · [最高法2024年法答网答疑，问题一](https://www.court.gov.cn/zixun/xiangqing/428772.html)

显式假设与未建模事项：第 27 条模型显式假设各复利结算期长度相等且每期适用同一期利率；第 29 条假设违约金与其他费用已折算为同年度基点。未建模事项包括 2020年8月20日之后新受理、且合同成立于该日之前的一审民间借贷案件的分段计息（第31条第2款）、第30条提前还款例外、多期部分清偿冲抵顺序，以及职业放贷人或合同效力认定等个案事实裁量。

## 专题增量：《刑法》第 70、71 条漏罪先并后减与新罪先减后并（`CnLaw/Semantics/CriminalSentenceMerge.lean`）

依据已收录的[《中华人民共和国刑法》（第一编 总则）](../corpus/criminal_law_general.md)第六十九条第一款、第七十条、第七十一条，在 `priorMonths ∈ [6, 240]`、`additionalMonths ∈ [6, 180]` 且 `served < priorMonths` 的整月范围内建立 `art70OmittedCrimeMerge` 与 `art71NewCrimeMerge`（已执行刑期参数采用 `Option Nat`，越界一律返回 `none`），共 11 条公开定理。下表均以原判既定执行刑为输入，按发现漏罪或实施新罪之时与刑期核算时相同的已服月数计算。若按原判各罪的宣告刑重新分档，还需输入这些刑期。

| 类别 / 法条依据 | 建模符号 | 证明定理 |
|---|---|---|
| **锚定理**：第 70 vs 71 条实际总服刑下限支配与严格高于条件 | `art70OmittedCrimeMerge`, `art71NewCrimeMerge` | `art71_total_lower_ge_art70` |
| **锚定理**：非 35 年跨档回落（或已服满 5 年）时总服刑上限支配 | `art70OmittedCrimeMerge`, `art71NewCrimeMerge`, `art69CapMonths` | `art71_total_upper_ge_art70_when_no_threshold_drop` |
| **锚定理**：`420 ≤ p + q`、`p - s + q < 420`、`0 < s < 60` 时本模型第 71 条总上限严格低于第 70 条 | `art70OmittedCrimeMerge`, `art71NewCrimeMerge`, `art69CapMonths` | `art71_total_upper_strictly_below_art70_inversion` |
| **锚定理（`decide` 零公理）**：15 年已服 10 年加 15 年（剩余最高 20 年、累计最高 30 年）、20 年已服 1 年加 15 年（上界倒挂 48 月）、5 年持平与 `none` 边界 | `art70OmittedCrimeMerge`, `art71NewCrimeMerge` | `art70_vs_art71_concrete_exceeds_cap`, `art70_vs_art71_concrete_35y_inversion`, `art70_vs_art71_concrete_boundary_and_none` |
| **规格刻画**：单时点输入超界 `none`、未开始执行（`servedMonths = none`）一致、区间非空与分档上限 | `art70OmittedCrimeMerge`, `art71NewCrimeMerge`, `effectiveServedMonths` | `art70_none_when_served_ge_prior`, `art71_none_when_served_ge_prior`, `art70_art71_agree_when_unserved`, `art70_outcome_well_formed`, `art71_outcome_well_formed` |

### 主法条与配套解释复核记录

本轮[逐件交叉核销清单](interpretation-crosscheck.md)覆盖 6 件劳动与人事争议文本、26 件民事解释及 22 项登记发现。下表提供其中四项通往语义模型的入口。

| 发现与主法条 | 配套解释回应了什么 | 核验进度与剩余问题 |
|---|---|---|
| `54190c21107c` 劳动合同法第14条第2款第（三）项 | [劳动争议解释（二）第10条](../corpus/labor_dispute_interp2.md)规定四种认定“连续订立二次”的情形。 | 次数条件已与续订条件联验。劳动者意愿及法定排除情形仍须分别核定。[模型与证明 #33](https://github.com/lean-cn-law/lean-cn-law/pull/33) |
| `7656e5a94321` 公司法第15条第3款 | [担保制度解释第10条](../corpus/civil_code_security_interp.md)明确一人有限责任公司为股东担保时，公司以违反决议程序为由否认担保责任的抗辩不能成立。 | [现有模型](../CnLaw/Semantics/CompanyLaw.lean)区分该对外责任规则与内部回避表决；一人股份公司的适用仍需核对。 |
| `5a5903d5a125` 企业破产法第113条第3款 | [破产法规定（二）第24条第3款](../corpus/bankruptcy_interp2.md)处理返还第1款第（二）项非正常收入形成的债权，其中高于职工平均工资的部分可作为普通破产债权清偿。 | 该情形应从“超额部分去向未规定”的表述中剔除。已入库现行解释与[未结案件过渡规定第15条](../corpus/bankruptcy_pending_cases.md)。`art24_returned_wages_iff`、`art24_other_bases` 和 `art15_scope_iff` 联核主法的平均工资基准与过渡案件范围。[复核 #27](https://github.com/lean-cn-law/lean-cn-law/issues/27) |
| `58844d14a402` 企业破产法第31、32条 | [破产法规定（二）第10条](../corpus/bankruptcy_interp2.md)对行政清理、强制清算转入破产程序另定撤销期间起算点。 | `art10_anchors` 分别核验普通申请、行政清理和强制清算的参照日；`art10_window_iff` 联核参照日前行为的回溯窗口。 |

---

## 受益所有人信息管理办法

中国人民银行、国家市场监督管理总局令〔2024〕第3号，落款2024年4月29日，自2024年11月1日起施行，层级为部门规章。[入库正文](../corpus/beneficial_ownership_measures.md)取自[国务院公报](https://www.gov.cn/gongbao/2024/issue_11386/202406/content_6955755.html)，与[司法部所载文本](https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202412/t20241224_511771.html)交叉核对。统一排版空白后固定正文指纹。未核实的第三方语料路径留空。

编号与顺序证明覆盖第1至17条。全库引用核验覆盖本办法的4组引用，即第6条第2款指向同条第1款、第8条第1款指向第6条、第10条指向第3条、第11条第2款指向第6条第1款。同一款内多次引用同一目标只计一次。第3条的实质要件见下节。

### 第3条 · 承诺免报

[第3条原文](../corpus/beneficial_ownership_measures.md)要求资本不超过 1,000 万元人民币（或等值外币），股东、合伙人全部为自然人，并满足两项要求：股东、合伙人以外的自然人没有实际控制或获益；也没有人通过股权、合伙权益以外的方式控制或获益。只有作出承诺且所有条件均满足，主体才能依本条免报。

[Lean 模型](../CnLaw/Semantics/BeneficialOwnership.lean)接收已核定的人民币分值及上述事实。`exemption_iff` 证明每一条件均为必要条件、合在一起构成充分条件。`capital_threshold` 和 `one_fen_boundary` 验证其他条件相同时，资本恰为 1,000 万元可免报，高出一分即不满足本条。未确认本主体适用第3条时，`exemption_none_iff` 证明结果为 `none`。第二条的主体归类、第八条的外国公司分支机构规则、第十条的变更备案期限另行判断。

## 《民法典》第414条第1款两笔抵押权清偿顺位

### 1. 适用范围与22条语义定理（`CnLaw/Semantics/MortgagePriority.lean`）

`MortgageRegistration` 区分已登记时间序号与未登记；`MortgageClaim` 保存整数分债权额及登记状态。公开入口 `distribute` 要求 `article414Applicable = true`、两笔债权均为正且登记信息能确定本条顺序。已登记时间序号必须保留实际先后；相同序号表示输入未区分先后，而非自动认定真实同刻或断定法律存在缺陷。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第414条第1款第（一）项：已登记按时间先后 | `registrationOrder` | `earlier_registration_first`, `later_registration_second` |
| 第（二）项：已登记先于未登记；第（三）项：均未登记按比例 | `registrationOrder` | `registered_before_unregistered`, `unregistered_pair_proportional` |
| 同刻不任意排序；登记组合是否可确定 | `HasDeterminateOrder`, `registrationOrder`, `distribute` | `same_registration_time_requires_review`, `registrationOrder_isSome_iff` |
| 适用前提、正债权、顺位路由与全部 `none` 分支 | `ValidClaims`, `distribute` | `distribute_eq_some_of_supported`, `distribute_none_iff` |
| 正分母、零价款、足额与超额价款、分配与总额守恒、不超额 | `ExactDistribution`, `allocate` | `allocation_denominator_positive`, `zero_proceeds_allocate`, `full_claims_when_proceeds_cover_total`, `allocation_conserved`, `proceeds_accounted_for`, `allocation_no_overpayment` |
| 固定顺位的优先性与价款单调性 | `allocate` | `first_priority_not_bypassed`, `second_priority_not_bypassed`, `allocation_monotone_proceeds` |
| 未登记比例的对称性与交叉相乘 | `allocate` | `proportional_swap`, `proportional_ratio` |
| 登记先后、未登记比例及分以下边界算例 | `distribute` | `earlier_registered_distribution_example`, `unregistered_distribution_example`, `fractional_fen_preserved` |

输出 `firstNum / denominator`、`secondNum / denominator` 以分计，共同分母恒正；`surplusFen` 记录超过两债总额的价款，不计入两债受偿。底层算术允许零债权防御性输入，但公开法条入口拒绝零债权。22条公开定理均登记于 `CnLaw/AxiomAudit.lean`。

**法律边界：**模型仅覆盖第414条第1款的两笔抵押权，外部须确认权利与债权效力、同一财产、拍卖或变卖价款、登记状态及实际时间先后。第414条第2款参照适用、任意数量担保权利、第415—416条、留置权、建设工程价款优先权、最高额抵押、债权转让、执行分配及超额价款后续归属均不自动纳入。本专题不新增 `SEMANTIC_FAULTS` 或修法草案。

---

## 《民法典》担保物权跨类竞合与超级优先权顺位（`CnLaw/Semantics/SecurityPriority.lean`）

本节比较同一动产上已核定有效的担保物权；留置权须在先前抵押或质押之后成立。第 57 条第 1 款的事实核验入口 `compareWithPriorFloatingMortgage` 复用 `art57FloatingPriority`，核对权利人身份、交易、担保债权、标的物及经核定的交付后法定期间。下列第 10/11 日例假定届满日已核定且无需顺延。交付前登记或同日先后不明，以及两项质权之间的顺位，均返回待核定。


语料依据：`corpus/civil_code_property.md`（第 414、415、416、456 条）与 `corpus/civil_code_security_interp.md`（第 57 条）。本专题为现行规则正面实现核验（15 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 416 条但书、第 456 条：留置权绝对优先于包括 10 日价款超级优先权在内的所有非留置担保物权 | `SecurityRight.lien`, `pairwisePriority` | `lien_beats_all_non_lien_including_pmsi` |
| 第 416 条、《担保制度解释》第 57 条第 1、2 款：交付后 10 日内登记反转在先浮动抵押权与质权 | `isQualifyingPmsi`, `effectiveNonSuperRight`, `pairwisePriority` | `pmsi_within_10_days_reverses_prior_floating_mortgage`, `pmsi_within_10_days_beats_pledge` |
| 顺位判定全称反对称性（交换左右参数严格镜像翻转） | `pairwisePriority`, `flipOutcome` | `pairwise_priority_antisymmetric` |
| 严格顺位变价款分配守恒、不超额与先顺位足额优先 | `distributeStrictPriority` | `distribute_conserved_and_senior_first` |
| 第 10 日 vs 第 11 日 40 万元断崖算例与第 415/456/57 条全矩阵具体核验（具体数字 `rfl`） | `pairwisePriority`, `distributeStrictPriority` | `pmsi_day10_vs_day11_cliff_concrete`, `cross_type_priority_matrix_concrete` |
| `Option.none` 未登记分支、超 10 日退化分支与多个价款优先权按登记先后排序（解释第 57 条第 3 款） | `isQualifyingPmsi`, `pairwisePriority` | `pmsi_unregistered_loses_super_priority`, `unregistered_mortgages_pro_rata`, `pmsi_after_10_days_loses_to_prior_mortgage`, `multiple_pmsi_ordered_by_registration` |
| 后设留置权及两笔抵押的三方顺位，第十日与第十一日两种结果，交付当日登记先后待核 | `pairwisePriority` | `lien_price_floating_three_claims` |

**建模边界：**未建模多个留置权竞合、同日登记与交付的微观时分秒先后（返回 `undetermined`）、交付前预先登记、善意取得与担保合同效力审查。

---

## 《民法典》第1121条第2款 v0.2 精校映射（`CnLaw/Semantics/Succession.lean`，第二阶段 v0.2 增量）

> 本节仅补充 v0.2 精校内容；上方第一期中关于第 1121 条的映射与“死锁”表述作为归档保持不变。

| 法定条款项 | 规范主题 | Lean 4 建模符号 | 核心证明定理 |
|---|---|---|---|
| 《民法典》第1121条第2款（v0.2 勘误） | 忠实枚举两句适用条件；“均无其他继承人”定位为文本枚举不完备而非互推死锁 | `resolveDeathOrderLiteral`, `resolveDeathOrderPatched` | `diesBeforeLiteral_ignores_counterparty`, `art1121_literal_none_iff`, `art1121_literal_covered_is_some`, `art1121_literal_never_mutual_predecease`, `art1121_literal_eq_patched_when_text_covers` |
| 《民法典》第1121条第2款（三人事故） | 两种“其他继承人”范围下的夫妻成对推定 | `OtherHeirScope`, `art1121SpousesExample` | `art1121_three_person_heir_scope_divergence` |

未建模事项：事故死亡时间的证据认定、继承关系的事实认定、债权人/受遗赠人利益与无人继承遗产归属的具体清算，以及法院对“其他继承人”范围的个案裁量。

---

## 《刑法》减刑与假释最低实际执行刑期及禁止假释边界（`CnLaw/Semantics/CriminalCommutationParole.lean`）

第 79 条是办理程序背景。本模块在第 81 条下只判断已经核实且仍在执行的有期或无期徒刑的时间与禁止条件。有期徒刑的 6 至 300 月涵盖普通及数罪并罚刑期的外部界限，具体判决、刑期折抵及正在执行的状态由调用方核定；已服月数达到或超过原判值返回未适用。两项限制减刑死缓转换情形只核验第 78 条执行底线；假释入口与禁止条件查询对这两类输入均返回未适用。


语料依据：`corpus/criminal_law_general.md`（第 78、79、81 条）。本专题为现行规则正面实现核验（12 条公开定理），不新增 `SEMANTIC_FAULTS` 或修法草案。

| 法定条款项 / 核验目的 | 建模符号 | 证明定理 |
|---|---|---|
| 第 78 条第 2 款第（一）项：二分之一底线整月向上取整精确等价 `2 * actual ≥ orig` | `ceilHalfMonths` | `ceilHalfMonths_exact_iff` |
| 第 78 条第 2 款：任意多轮连续减刑不击穿二分之一底线（列表归纳） | `applyOneCommutation`, `applyCommutationRounds` | `multi_round_commutation_never_breaches_half_floor` |
| 第 78 条第 2 款第（二）（三）项：无期 13 年（156 月）< 限制减刑死缓减为 25 年有期（240 月）< 减为无期（300 月） | `commutationFloorMonths` | `art78_heavy_sentence_floor_ladder` |
| 第 81 条第 1、2 款：累犯与 10 年以上暴力重罪绝对禁止假释凌驾于最高法特殊核准之上 | `isParoleAbsolutelyBarred`, `paroleStatutoryEligible` | `art81_hard_bar_overrides_spc_approval`, `art81_recidivist_always_barred`, `art81_spc_waives_time_when_not_barred` |
| 奇数月减刑（15→8 月）与暴力重罪 119 月 vs 120 月假释红线具体算例（`decide`） | `applyCommutationRounds`, `paroleStatutoryEligible` | `art78_odd_month_and_multi_round_concrete`, `art81_violent_10y_cliff_concrete` |
| `Option.none` 缺失已服刑期分支及管制/拘役非适用刑种返回 `none` | `paroleStatutoryEligible` | `parole_none_when_served_missing`, `parole_none_for_surveillance_and_detention` |

**建模边界：**悔改表现、立功/重大立功、再犯罪危险、社区影响等实质裁量要件由外部司法认定；未建模非限制减刑普通死缓衔接及假释考验期/撤销规则（第 83–86 条）。

---

## 违约金调整与定金救济（民法典第585–588条）

| 条文 | 前提与核验结果 | Lean 定理 |
|---|---|---|
| 第585条第2款、合同编通则解释第64条第3款 | 减额或增额须有请求，裁决金额由外部给出，并核对调整方向。单凭禁止调整的约定不能阻却调整。 | `art585_decrease_award_iff`、`art585_increase_award_iff`、`art585_no_request_preserves_agreed`、`art64_exclusion_alone_does_not_change_award` |
| 解释第65条 | 用整数交叉乘法精确检验约定额是否严格超过损失的130%。法院结合个案情形裁量，恶意违约请求减少的一般不予支持。裁决金额另行输入。 | `art65_high_reference_iff`、`art65_reference_floor`、`art588_art65_optimal_remedy_flip_concrete` |
| 第586–588条 | 定金有效、实交且罚则适用时，净救济扣除返还本金。超额可赔损失获得支持时，净额等于有效定金与该损失的较大值，精确至五分之一分。 | `art587_no_applicable_penalty`、`art588_deposit_topup_eq_max`、`art586_art588_deposit_cap_and_topup_concrete` |

[模型与证明](../CnLaw/Semantics/LiquidatedDamagesAdjustment.lean) · [民法典合同编](../corpus/civil_code_contracts.md) · [最高法合同编通则解释](../corpus/civil_code_contract_general_interp.md)

---

## 混合共同担保与保证期间

[民法典物权编第 392 条](../corpus/civil_code_property.md)、[合同编第 692–694 条](../corpus/civil_code_contracts.md)、[担保制度解释第 13、14、18 条](../corpus/civil_code_security_interp.md)对应同一 [Lean 模块](../CnLaw/Semantics/MixedJointGuarantee.lean) 的 21 个公开定理。

| 规则 | 模型与证明 |
|---|---|
| 已具备实现条件，顺序无约定或约定不明。债务人物保先行，第三人责任受上限约束。 | `art392Enforce`、`art392_conserved_and_debtor_collateral_first`、`art392_none_debtor_collateral_conserved` |
| 两名第三人约定相互追偿并按实付额分担时，按约定份额处理。连带共同担保、约定相互追偿但未定份额，或符合第 13 条第 2 款的同一合同书签章等情形，按已核定比例分担向债务人不能追偿的部分。其余情形不支持分担请求。 | `art13Contribution`、`art13_distinct_bases`、`art13_share_within_base`、`art13_loss_evidence`。实付额和不能追偿额分别输入，后者不明或高于实付额时，比例分担结果待核定。计算以精确分数表示，3 分的二分之一为 3/2 分。 |
| 担保人受让债权视为承担担保责任。其作为债权人的履行请求和作为担保人的分担请求有不同法律效果。 | `art14AssignedClaim`、`art14_claim_assignment_cannot_bypass_art13`、`art392_art13_art14_concrete` |
| 约定期间早于或同时届满，视为没有约定。没有约定或约定不明时采用已依法核实的六个月届满日，约定晚于主债务期限时按约定。 | `effectiveGuaranteeEndDay`、`art692_early_or_equal_resets_to_six_months`、`art692_later_agreement_preserved`。输入按日，第 692 条第 3 款的宽限期、历月末日及法定休假日均须先行核定。 |
| 一般保证取对债务人的首次有效起诉或仲裁；连带责任保证取首次有效请求保证人承担责任。记录不明时待核实；若查明截至保证期间届满仍无相应行为，期间要件未满足。 | `art693Timely`、`art693_general_only_uses_debtor_proceedings`、`art693_joint_only_uses_demand`、`art693_first_action_boundary`、`art693_absence_and_unknown`、`art692_art693_period_concrete` |
| 内部分担守恒。两个互补份额以同一分母表示时，精确金额之和等于分担基数。 | `art13_two_shares_conserved` |
| 按第 693 条及时行权后，第 694 条区分时效起算。一般保证取依法核定的拒绝权消灭日或对应解释第 28 条的起算日，连带责任保证取首次有效请求日。 | `art694StartDay`、`art694_general_trigger`、`art694_joint_first_timely_request`、`art694_requires_timely_action` |
| 《担保制度解释》第 18 条的对象是债务人。第三人承担担保责任或赔偿责任后，以实际承担额扣除已追回的款项为剩余追偿额；同一债务仍有债务人自己的有效物保时，可在余额内行使相应物保。 | `art18DebtorRecourse`、`art18_balance_and_security`、`art18_payment_forms_and_guard`、`art694_art18_concrete` |

第 392 条假定担保有效，第 13 条算例中尚无重复受偿。另定分担基数、三方以上的具体比例、撤诉等影响行权效力的情形均需另行认定。第 18 条赔偿责任须已依法承担。第 693、694 条只处理普通起诉、仲裁和请求路径；解释第 27 条公证债权文书直接执行等特别情形另行处理。第 28 条涉及的执行裁定送达、一年期间与可供执行财产及知道或应当知道等起算事实，须由外部查明；本模型限定该日期晚于主债务期限。

## 立法法（2023 年修正）

[查看全部 120 条的法源、规则前提与逐条核验记录](https://github.com/lean-cn-law/lean-cn-law/blob/main/docs/legislation-law.md)

国家立法权、法律保留和委托制定行政法规分别见第 10–12 条。第 13–16 条规定授权事项、范围和期限、授权终止、禁止转授权以及暂时调整或停止适用的条件。税收基本制度的例子检验国务院直接行使授权、地域范围、最后一日与另定期限。对第 12 条“等事项”的开放式排除须有法学复核依据。未查明其他除外事项或已查明存在除外事项的，均不能据此确认授权。法律保留事项是否涉及司法制度、期限的历法换算以及改革试点的实际范围由调用者提供。第 61、63、65 条的检验包括施行日期、修改后公布新文本、废止公布的例外和条款项目的编号方式。[2023 年版原文](../corpus/legislation_law.md) · [权限与法律结构](../CnLaw/Semantics/Legislation/Authority.lean)

第 98–104 条分别建模法定位阶、地域内的依法变通、同一机关的新法与特别规定、保护权利利益的溯及例外。第 105–106 条检验无法确定适用时的裁决机关。地方性法规与部门规章冲突须先由国务院提出意见；如认为应适用部门规章，才提请全国人大常委会裁决。查询结果区分事实不足、已知不具备第 105 条条件和已具备法定裁决条件。这些模型核验列明的条款，不推断具体案件中的事实、规范适用范围或冲突是否已成立。[效力与裁决](../CnLaw/Semantics/Legislation/Conflict.lean)

第 18、30 条的联名提案路径分别要求至少 30 名全国人大代表、10 名常委会组成人员。人数达标后仍须决定是否列入议程。第 27、44、52 条的表决以相应机关的全体成员为分母。模型验证过半数的充要条件、无效票数输入和出席者过半但全体未过半的情形。[程序模型](../CnLaw/Semantics/Legislation/Procedure.lean)

[第一至十六条逐条核验](legislation-foundations.md)

第 17–54 条的提案资格、程序先后、审议例外、听取意见、表决公布及法律解释详见[全国人大及其常委会立法程序逐条核验](legislation-npc.md)。

法律配套期限、国务院与地方立法、第 81 条批准和第 93 条规章实施满两年等条件见[第 55–97 条逐款核验](legislation-local.md)。

[第 98–120 条逐条核验：规范适用、备案审查与附则](legislation-review.md)

## 《民法典》第一编总则与继承开始日期

总则编于2020年5月28日通过，2021年1月1日施行。第一至二百零四条进入结构核验，共299款、78项。[总则编原文](../corpus/civil_code_general.md) · [最高人民法院公布的全文](https://www.court.gov.cn/zixun/xiangqing/233181.html)

| 依据 | 可验证规则 |
|---|---|
| 第46条 | 利害关系人可在下落不明满四年时申请宣告死亡。因意外事件下落不明者，满二年即可申请，有关机关证明不可能生存的，申请不受二年限制。 `ordinary_application_iff`、`accident_application_iff` 与 `application_boundaries` 分别检验申请资格、证明例外和期限端点。 |
| 第47条 | 同一人的利害关系人分别申请宣告失踪和宣告死亡，且符合死亡宣告条件时，法院应当宣告死亡。 `competing_applications_iff` 核验竞争申请的触发条件。 |
| 第48条、第1121条第1款、继承编解释（一）第1条 | 生理死亡时继承开始。法院作出死亡宣告时，通常取判决作出之日。因意外事件下落不明宣告死亡的，取意外事件发生之日。 `succession_dates` 和 `accident_date_independent_of_judgment` 连接两编。尚待宣告且无生理死亡事实时，模型不产生继承开始日期。 |

利害关系、下落不明原因、经过的完整法定年数、有关机关的证明及法院有无作出宣告，均由案件证据提供。[模型与定理](../CnLaw/Semantics/DeclarationOfDeath.lean) · [继承编原文](../corpus/civil_code_succession.md) · [继承编解释（一）](../corpus/civil_code_succession_interp1.md)

## 《民法典》第四编人格权与肖像许可使用

[人格权编](../corpus/civil_code_personality.md)收录第989—1039条，共51条、73款、30项。依第1022条第1款，许可期限未约定或约定不明确时，双方均可随时解除，同时负有合理提前通知义务。第2款处理期限约定明确的情形。肖像权人有正当理由的可以解除，并应合理提前通知。解除造成对方损失时，除不可归责于肖像权人的事由外，应赔偿损失。

`fixed_term_iff`、`indefinite_either_party` 与 `exercise_requires_both` 区分解除权与通知义务。第2款的末句由 `compensation_iff` 在依法解除固定期限许可的场景内验证，输入包括解除与损失间的因果关系和免责事由。正当理由、提前期限是否合理、损失及归责由个案认定。第1023条的姓名等许可使用与自然人声音保护分别参照肖像许可使用、肖像权保护的有关规定，`distinct_analogies` 区分两种参照范围。[模型与定理](../CnLaw/Semantics/PortraitLicence.lean)

## 《民法典》第五编婚姻家庭与协议离婚

[婚姻家庭编](../corpus/civil_code_family.md)收录第1040—1118条，共79条、127款、36项。第1076条要求双方自愿，签订载明子女抚养、财产和债务处理等合意的书面协议，共同亲自申请登记。第1077条规定两个相继的三十日期间。收到申请次日起算，第一个期间内任何一方不愿离婚可申请撤回。第一个期间届满次日起，双方可在第二个期间内亲自申请发证，逾期未申请视为撤回。第1078条要求登记机关查明自愿与协议内容后予以登记、发证。

`distinct_windows` 证明两个期间没有交叠，`late_without_joint_filing` 与 `timely_filing_prevents_lapse` 区分逾期未申请与已按时申请、等待审查。`actual_withdrawal_precludes_deemed` 证明已有效撤回的申请在第二个期间届满后仍保持实际撤回这一分类。模型以受理后经过的日序计时，以经核实的法定休假日顺延天数为输入，记录实际有效撤回和双方亲自申请。民政部《婚姻登记工作规范》第50条明确两段期间的起算与末日顺延。无顺延时，第30日仍可撤回，第31日至第60日可共同申请发证。[模型与定理](../CnLaw/Semantics/DivorceRegistration.lean) · [民政部规范](https://www.wxbh.gov.cn/doc/2025/05/12/4561089.shtml)

第1099条、第1103条中带项号的连续引文也纳入检查。回归测试逐一核对两条的八处条款引用，并查验第1093、1094条第3项和第1098条第1项在目标正文中的位置。[引用测试](../scripts/test_contract_corpus.py)

## 民法典的编、章、节引用

结构审计按正文印出的层级定位。第 497 条第 1 款第 1 项指向第一编第六章第三节（第 143–157 条），第 1001 条并列指向第一编和第五编。《民法典时间效力规定》第 20 条引“民法典第三编第四章和第五章”，两个目标分别为第 509–534 条和第 535–542 条。清单分别记录七编正文的 15 个目标及五份司法解释的 23 个目标出现次数，逐项附来源款、行号、引用文字和目的条号区间。适用其中哪些条文，还要读引文的限定语（例如第 285 条特指物业服务合同）。[机器生成的逐项记录](https://github.com/lean-cn-law/lean-cn-law/blob/main/reports/civil_structure_refs.json)

## 《民法典》第七编侵权责任与数人侵权

[侵权责任编](../corpus/civil_code_tort.md)收录第1164—1258条，共95条、120款、11项。第1168条的共同实施侵权、造成损害适用连带责任。第1170条要求多人实施危险行为，且其中一人或数人的行为确实致害。可以确定具体侵权人时由侵权人承担责任，不能确定时由行为人承担连带责任。

第1171条与第1172条均涉及分别实施侵权、造成同一损害。各人的侵权行为均足以造成全部损害时，第1171条规定连带责任。属于第1172条的按份责任时，能确定责任大小则各自承担相应责任，难以确定则平均承担。 `independent_sufficiency_controls` 与 `separate_acts_fallback` 核验两条交界。三人平均承担时每人份额为1/3。人数、共同实施、因果关系、行为是否各自充分及相应份额能否确定，均由个案认定。[模型与定理](../CnLaw/Semantics/MultipleTortfeasors.lean)

## 第三人致伤与工伤保险待遇

法释〔2014〕9号自2014年9月1日起施行。第八条处理职工因第三人原因受伤后，职工或者其近亲属有关工伤认定与待遇的请求。模型以致伤原因、诉讼经过、收款和医疗费归属的查明结果为输入。[最高人民法院公布文本](https://www.court.gov.cn/fabu/xiangqing/6775.html) · [归档条文](../corpus/work_injury_admin_interp.md) · [模型与定理](../CnLaw/Semantics/ThirdPartyWorkInjury.lean)

| 款次 | 审查问题 | 法律后果 |
|---|---|---|
| 第一款 | 行政部门是否以职工或其近亲属已起诉第三人或已获民事赔偿为由，不予受理申请或不予认定工伤？ | 所称事实属实，该理由依法不足；查明不实，理由与证据矛盾；尚未查明，需补充证据。确属其他理由时另行审查。工伤认定仍须审查其他要件。 |
| 第二款 | 行政部门已作出工伤认定，职工或其近亲属是否起诉请求经办机构支付待遇？ | 查明未起诉第三人**或者**尚未获得民事赔偿，法院即应支持请求。若两项均待查，或已起诉并获赔，该款本身不能确定请求结果。待遇项目与金额另行核定。 |
| 第三款 | 经办机构是否以职工或其近亲属已起诉致伤第三人为由拒付工伤待遇？ | 确已起诉，法院不支持该理由，第三人已实际支付的医疗费用除外；查明未起诉，理由与事实矛盾；起诉情况不明，待查。其他拒付理由另行审查。 |

例如，第三人或代其付款的保险人直接向医院支付4,000元，凭证能核对到职工的同一笔1万元账单，第三款例外就覆盖4,000元，余下6,000元仍须按待遇条件核验。医院收款本身不能确定职工或近亲属已获民事赔偿。有赔偿判决且查明该账单尚未支付时，例外金额为零。实付或款项归属不明、归入该笔费用的金额超过账单时，须核对证据。其他损失的赔款不计入该笔医疗费。

## 《民法典》七编与附则的全文核验

第一编1—204、第二编205—462、第三编463—988、第四编989—1039、第五编1040—1118、第六编1119—1163、第七编1164—1258，附则1259—1260。 `CnLaw.CivilCode.complete_numbering` 连接八份真实语料的 Lean 骨架，证明首条为1、其后每条递增1，合计1260条。[全编证明](../CnLaw/CivilCode.lean)

原文以2020年5月28日通过、2021年1月1日起施行的公布本为准，分别与最高人民法院全文及岳阳市政府刊载的主席令第四十五号核对。比较依次保留阿拉伯数字条号、每段正文及各项的换行和标点，仅忽略段内排版空白。两个公布文本与仓库全部1260条产生相同的 SHA-256。测试另扫描正文与项中的每个明确条号，共62次，逐一核对其对应的实际引用。合同编第466、474、475、484、485条分别指向总则第142、137、141、137、141条。全库现有外部目标中已无《民法典》条号。[最高人民法院全文](https://www.court.gov.cn/zixun/xiangqing/233181.html) · [岳阳市政府公布本](https://www.yueyang.gov.cn/web/2570/2611/3940/content_1738813.html) · [全文与引用回归测试](../scripts/test_civil_code_complete.py)

[附则](../corpus/civil_code_supplementary.md)第1259条规定“以上”“以下”“以内”“届满”包括本数，“不满”“超过”“以外”不包括本数。 `exact_endpoint` 验证端点分类，`within_iff`、`exceeds_iff` 用于具体数量区间。第1260条规定法典施行日期与九部法律同时废止。 `repeal_iff`、`nine_distinct_repeals`、`commencement_boundaries` 检验名单与生效日。具体案件的时间效力另按时间效力司法解释处理。[模型与定理](../CnLaw/Semantics/CivilCodeSupplement.lean) · [时间效力规定](../corpus/civil_code_time_effect.md)

## 《保险法》第五十六条：财产保险中的重复保险

本模型适用于普通财产保险。依《保险法》第一百八十二条，海上保险优先适用《海商法》的有关规定，另行审查。依第五十六条第四款，应查明至少有两份分别与不同保险人订立的有效合同，承保同一标的、同一保险利益及同一事故，且相应保险金额总和**超过**保险价值。模型保留各合同的投保人，另行记录事故发生时就重合标的享有保险利益的人及其利益基础。两者须逐单查证。若一单保货主的所有权利益、另一单仅保承运人的责任利益，即使货物和事故相同，两单也不构成重复保险。其余条件可能满足而保险利益待查时，暂缓认定。[第五十六条原文](../corpus/insurance_law_2015_article_56.md) · [《保险法》第十二、四十八条](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5211796/content.html)

上海金融法院（2025）沪74民终147号案中，业主和搬运商分别投保，两单都将业主列为被保险人。法院查明，两单对本次事故中同一套传输腔室均足额承保业主的所有权利益，认定构成重复保险。02M保单有六家共保人，仍只计一份合同。055保单是另一份，计入后共两份。仅取02M首席保险人承保的设备价值的30%，加上055唯一保险人承保的100%，已知保额就达到设备价值的130%，足以核实超额。结算复核所用的保险人名册不完整，结果待核。法院对这套设备按每份合同各半分摊。法院另按合同免赔率和已付赔款确定保险人之间的摊赔额，模型对此不作自动核算。[上海金融法院二审判决](https://www.hshfy.sh.cn/shfy/web/flws_view.jsp?pa=adGFoPaOoMjAyNaOpu6Y3NMPx1tUxNDe6xSZ3c3hoPTIPdcssz)

迁移旧数据时，保留 `Risk.policyholder`。原有的数字利益编号本身不能证明谁在事故发生时享有何种权益。逐单核实后将权益人及依据填入 `Risk.interest`，任一待查时填 `none`。新 `Portfolio` 的第三个字段 `policyCount : Option Nat` 单独记录重合范围内不同有效合同数。经核实的一份共保合同填 `some 1`，即使有多家共保人，这一组仍不构成重复保险。两份有效合同填 `some 2`。份数待查填 `none`，其余条件可能满足时暂缓认定。保险人名册的行数不能代替合同份数。

核实属于同一风险的已知保额小计若已超过保险价值，即可确认超额。小计未超过时，须查齐才可排除超额。模型待全部承保人（含未被索赔者）查齐后，再以完整分母计算份额。已知名单不全、完整性不明、适用制度或承保事实待查，均暂缓结算。完整名单的总额等于保险价值时不构成重复保险。

依2026年5月1日起施行的《海商法》第二百五十一条，除合同另有约定外，被保险人可以向任何保险人索赔，合计受偿以标的受损价值为限；保险人支付超过其按保额比例应负担的金额时，可以向未足额负担者追偿。[《海商法》第二百五十一条](https://www.ssf.gov.cn/portal/rootfiles/2025/12/10/1767095839072960-1767095839080717.pdf#page=71)

应先逐份按第五十五条等规定查明有效保额，再将同一保险人的同一风险保额归并为一行。模型不将归并数自动截断至保险价值。保险人编号重复、保额为零，或保险价值为零却录入正的有效保额，须纠正数据。第二款的上限约束各保险人**合计赔款**，合同另有分摊约定时也适用。总赔款已核定且未超过保险价值，有适用的约定则依约分摊，否则各保险人按其有效保额占全部有效保额的比例承担。应赔总额或适用的条款待查时不出具分摊额。第一款的通知义务和第三款赋予投保人就超额部分请求各保险人按比例返还保险费的权利另行处理。[模型与定理](../CnLaw/Semantics/DoubleInsurance.lean)

保险价值100万元，保额分别为80万元和40万元，已核定应赔60万元时，法定分摊额分别为40万元和20万元。第二份保额降至20万元时，合计恰等于保险价值。 `two_insurer_awards` 与 `definition_boundaries` 核验上述两例。 `statutory_conserves` 证明任意数量保险人的分摊额合计等于已核定应赔总额。 `fractional_fen` 核验一分钱由两家等额承保的保险人分摊时，各负担精确的二分之一分，尚未作支付取整。
