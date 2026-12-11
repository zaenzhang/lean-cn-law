import CnLaw

open CnLaw
open CnLaw.Generated
open CnLaw.Semantics.LaborContract
open CnLaw.Semantics.IncomeTax
open CnLaw.Semantics.Succession
open CnLaw.Semantics.OwnersVoting
open CnLaw.Semantics.MortgagePriority
open CnLaw.Semantics.ContractDeposit
open CnLaw.Semantics.Bankruptcy
open CnLaw.Semantics.LaborDispute
open CnLaw.Semantics.CivilProcedureAndCompensation
open CnLaw.Semantics.CompanyLaw
open CnLaw.Semantics.PrivateLending

private def formatFen (fen : Nat) : String :=
  let yuan := fen / 100
  let cents := fen % 100
  let centStr := if cents < 10 then s!"0{cents}" else s!"{cents}"
  s!"{yuan}.{centStr} 元"

private def formatFrac (f : Frac) : String :=
  let g := Nat.gcd f.num f.den
  if g == 0 then s!"{f.num}/{f.den}" else s!"{f.num / g}/{f.den / g}"

/-- 五分之一分 = 千分之二元，保留三位小数，不截断不足一分的金额。 -/
private def formatFifthFen (amount : Nat) : String :=
  let mills := amount % 500 * 2
  let digits := if mills < 10 then s!"00{mills}" else if mills < 100 then s!"0{mills}" else s!"{mills}"
  s!"{amount / 500}.{digits} 元"

/-- 分母来自已证明正值的精确分配；仅在可整除时转成整数分。 -/
private def formatExactFen (num den : Nat) : String :=
  if num % den == 0 then formatFen (num / den)
  else
    let g := Nat.gcd num den
    s!"{num / g}/{den / g} 分"

open CnLaw.Semantics.MixedJointGuarantee in
def main : IO Unit := do
  IO.println ""
  IO.println "======================================================================"
  IO.println "  lean-cn-law 中国法律 Lean 4 形式化核验与立法漏洞审计报告"
  IO.println "======================================================================"

  let allSections := allStatutes.flatMap (·.sections)
  let numbered := allSections.filter (·.articleNo > 0)
  let unnumbered := allSections.filter (·.articleNo == 0)
  let totalArts := numbered.length
  let totalOpenTex := countOpenTextureSections numbered
  IO.println s!"[1] 规范骨架覆盖与内核证明（Skeleton Layer）"
  IO.println s!"    - 收录法规/解释数量: {allStatutes.length} 部"
  IO.println s!"    - 条文总数: {totalArts} 条；无条号正文: {unnumbered.length} 个"
  IO.println s!"    - 快照有效、可定位的交叉引用: {resolvedRefs.length} 处（allRefsOk = {allRefsOk resolvedRefs}）"
  IO.println s!"    - 可定位但涉及已废止条款的历史引用: {historicalRefs.length} 处"
  IO.println s!"    - 开放纹理/人类裁量条款数: {totalOpenTex} / {totalArts} 条"
  for st in allStatutes do
    let ot := countOpenTextureSections st.sections
    if st.expectedStartArticle == 0 then
      IO.println s!"      * {st.titleZh}（{st.level.labelZh}）: {st.sections.length} 个无条号正文，含开放纹理节点 {ot} 个"
    else
      IO.println s!"      * {st.titleZh}（{st.level.labelZh}）: {st.sections.length} 条, 编号连续={statuteNumberingOk st}, 开放纹理={ot} 条"

  IO.println ""
  IO.println "[2] 专题一：《劳动合同法》现行计算与修法补丁对比"
  let renewal : Art14RenewalCase :=
    { actualConsecutive := 1, art10Applies := true, events := [⟨.negotiatedExtension 12, true⟩],
      noArt39Or40Exclusion := true, employeeChoice := .proposesRenewal, employerConsentsRenewal := false }
  IO.println s!"    - 第14条与解释（二）第10条：一次固定期限合同，协商累计延长恰满一年，延长期已届满。次数条件满足={twoFixedTermsEstablished renewal.actualConsecutive renewal.art10Applies renewal.events}"
  IO.println s!"      劳动者提出续订、单位不同意、无法定排除情形。两种历史解读下应订立无固定期限合同：劳动者单方口径={mustSignOpenEndedWithArt10 .employeeUnilateral renewal}，双方同意口径={mustSignOpenEndedWithArt10 .mutualConsentOnly renewal}"
  let t20 : Tenure := { fullYears := 20, extraMonths := 0 }
  let avg := 1_000_000 -- 社平 10,000 元
  let wBefore := 3_000_000 -- 30,000 元
  let wAfter := 3_000_100  -- 30,001 元
  IO.println s!"    - 第47条第2款“双封顶”非单调悬崖（20年工龄，社平 {formatFen avg}）:"
  IO.println s!"      * 现行法 | 月薪 30,000 元 -> N = {formatFen (severanceFen t20 wBefore avg)}, 2N = {formatFen (unlawfulTerminationDamagesFen t20 wBefore avg)}"
  IO.println s!"      * 现行法 | 月薪 30,001 元 -> N = {formatFen (severanceFen t20 wAfter avg)}, 2N = {formatFen (unlawfulTerminationDamagesFen t20 wAfter avg)}"
  IO.println s!"      * 修法补丁 | 月薪 30,000 元 -> N = {formatFen (severancePatchedFen t20 wBefore avg)}"
  IO.println s!"      * 修法补丁 | 月薪 30,001 元 -> N = {formatFen (severancePatchedFen t20 wAfter avg)} （已证明全局单调，悬崖消除）"
  IO.println s!"    - 第19条试用期阶梯跳变: 35个月合同上限 = {maxProbationMonths (.fixedTerm 35)} 个月 vs 36个月合同上限 = {maxProbationMonths (.fixedTerm 36)} 个月"
  let pwAgreed := 1_500_000
  let pwSamePost := some 1_000_000
  let pwLocalMin := 250_000
  IO.println s!"    - 第20条 vs 实施条例第15条试用期工资底线分裂（约定 15,000 元，同岗最低 10,000 元，当地最低 2,500 元）:"
  IO.println s!"      * 下位法就低口径 = {formatFen (probationWageFloorFen .implArt15Min pwAgreed pwSamePost pwLocalMin)} | 第20条窄域就低口径 = {formatFen (probationWageFloorFen .statuteArt20Min pwAgreed pwSamePost pwLocalMin)} | 现行法就高口径 = {formatFen (probationWageFloorFen .implArt15Max pwAgreed pwSamePost pwLocalMin)} | 修法方案A补丁 = {formatFen (probationWagePatchedFen pwAgreed pwSamePost pwLocalMin)}"

  IO.println ""
  IO.println "[3] 专题二：《个人所得税法》年终奖六大悬崖与补丁对比"
  let cliffs : List (Nat × Nat) :=
    [ (3_600_000, 3_600_100)
    , (14_400_000, 14_400_100)
    , (30_000_000, 30_000_100)
    , (42_000_000, 42_000_100)
    , (66_000_000, 66_000_100)
    , (96_000_000, 96_000_100) ]
  for (b1, b2) in cliffs do
    let n1 := bonusSeparateNetFen b1
    let n2 := bonusSeparateNetFen b2
    let p1 := bonusPatchedNetFen b1
    let p2 := bonusPatchedNetFen b2
    IO.println s!"    - 奖金 {formatFen b1} -> {formatFen b2}:"
    IO.println s!"      * 现行单独计税净得: {formatFen n1} -> {formatFen n2} (倒挂损失: {formatFen (n1 - n2)})"
    IO.println s!"      * 修法补丁(12x扣除)净得: {formatFen p1} -> {formatFen p2} (净增: {formatFen (p2 - p1)})"
  let taxSep := totalTaxSeparateFen 5_000_000 8_400_000 3_000_000
  let taxComb := totalTaxCombinedFen 5_000_000 8_400_000 3_000_000
  IO.println s!"    - 低薪“负税基陷阱”（年薪5万、扣除8.4万、年终奖3万）: 单独计税={formatFen taxSep} vs 合并计税={formatFen taxComb}"

  IO.println ""
  IO.println "[4] 专题三：《民法典》继承编（第1119–1163条）漏洞与守恒验证"
  let pA : DisasterPerson := { id := "甲", hasOtherHeirs := false, generation := 1 }
  let pB : DisasterPerson := { id := "乙", hasOtherHeirs := false, generation := 1 }
  IO.println s!"    - 第1121条第2款“均无其他继承人”字面死锁: coveredByClause2={coveredByClause2 pA pB}, 甲先死={diesBeforeLiteral pA pB}, 乙先死={diesBeforeLiteral pB pA}"
  IO.println s!"    - 第1121条补丁裁决结果: {repr (resolveDeathOrderPatched pA pB)}（严格反对称、全覆盖）"
  let fam : FamilyCase :=
    { spouseId := some "配偶"
      children :=
        [ LinealDescendant.mk "长子" true []
        , LinealDescendant.mk "先亡次子" false
            [ LinealDescendant.mk "孙甲" true []
            , LinealDescendant.mk "孙乙" true [] ] ]
      livingParentIds := []
      widowedInLawIds := []
      hasFetus := false
      siblings := []
      grandparentIds := [] }
  let out := statutoryDistribute fam
  IO.println "    - 代位继承份额守恒示例（配偶 + 长子 + 先亡次子之二孙）:"
  for (who, sh) in out.firstOrderShares do
    IO.println s!"      * {who}: {formatFrac sh}"
  IO.println s!"      * 分配总和: {formatFrac (Frac.sum (out.firstOrderShares.map Prod.snd))}（Lean 4 已证对任意家庭结构恒等于 1/1）"

  IO.println ""
  IO.println "[5] 专题四：《企业破产法》清偿顺位守恒与表决门槛核验"
  let classes : ClaimClasses :=
    { feesFen := 50_000_000, commonBenefitFen := 30_000_000, employeeFen := 120_000_000
      taxSocialFen := 80_000_000, ordinaryFen := 1_000_000_000 }
  let estate := 400_000_000
  let dist := liquidate estate classes
  IO.println s!"    - 第113条清偿顺位（破产财产 {formatFen estate}，债权总额 {formatFen classes.totalFen}）:"
  IO.println s!"      * 破产费用 {formatFen dist.feesFen} / 共益债务 {formatFen dist.commonBenefitFen} / 职工债权 {formatFen dist.employeeFen} / 社保与税款 {formatFen dist.taxSocialFen} / 普通债权 {formatFen dist.ordinaryFen}"
  IO.println s!"      * 分配总额: {formatFen dist.totalFen}（Lean 4 已证恒等于 min(破产财产, 债权总额)，且无清偿倒挂）"
  let cb : ExpenseEvent := { kind := .commonBenefit, amountFen := 60_000_000 }
  let fee : ExpenseEvent := { kind := .fee, amountFen := 80_000_000 }
  let paidGo := payAsYouGo 100_000_000 [cb, fee]
  let paidRank := expensesByPriority 100_000_000 [cb, fee]
  IO.println s!"    - 第43条路径依赖（财产 100 万元，共益债务 60 万元先到期，破产费用 80 万元后到期）:"
  IO.println s!"      * 随时清偿 | 破产费用 {formatFen paidGo.feesFen}, 共益债务 {formatFen paidGo.commonBenefitFen}"
  IO.println s!"      * 静态顺位 | 破产费用 {formatFen paidRank.feesFen}, 共益债务 {formatFen paidRank.commonBenefitFen}"
  let voters : List Voter :=
    [ { claimFen := 500_000_000, secured := true, attends := true, votesYes := true }
    , { claimFen := 500_000_000, secured := true, attends := true, votesYes := true }
    , { claimFen := 500_000_000, secured := true, attends := true, votesYes := true }
    , { claimFen := 600_000_000, secured := false, attends := true, votesYes := false }
    , { claimFen := 400_000_000, secured := false, attends := true, votesYes := false } ]
  IO.println s!"    - 第64条第1款分子口径分裂（3 户担保债权人同意、2 户无担保债权人反对）:"
  IO.println s!"      * 字面口径通过={art64Passes .allYesVoters voters}, 限缩口径通过={art64Passes .unsecuredYesOnly voters}, 同口径补丁通过={art64PatchedPasses voters}"
  let employees : List PlanCreditor := [⟨1, some true, [⟨.employee, 100, 99⟩]⟩]
  let taxes := fun paid => [PlanCreditor.mk 2 (some false) [⟨.tax, 100, paid⟩]]
  let employeeTaxResult := fun group =>
    match art87EmployeeTaxCondition employees group with
    | some true => "满足"
    | some false => "不满足"
    | none => "名册无效"
  IO.println s!"    - 第87条第2款第2项：职工组已通过，税款组未通过，税款债权 100 分。"
  IO.println s!"      * 草案付 100 分：{employeeTaxResult (taxes 100)}；付 99 分：{employeeTaxResult (taxes 99)}"
  let ordinaryGroup := voters.filter (fun v => !v.secured)
  let assentingGroup := ordinaryGroup.map (fun v => { v with votesYes := true })
  let floorFen := dist.ordinaryFen
  let itemResult := fun group planFen =>
    match art87OrdinaryCondition estate classes group planFen with
    | some true => "满足"
    | some false => "不满足"
    | none => "无法比较"
  IO.println s!"    - 第87条第2款第3项（提请批准时普通债权清算可获 {formatFen floorFen}）:"
  IO.println s!"      * 普通债权组未通过，等额{itemResult ordinaryGroup floorFen}，少一分{itemResult ordinaryGroup (floorFen - 1)}"
  IO.println s!"      * 普通债权组已通过，少一分{itemResult assentingGroup (floorFen - 1)}"
  IO.println s!"    - 第113条第3款（职工监事月薪 4,000 元、平均工资 6,000 元、欠薪 6 个月）: 实欠 {formatFen (6 * 400_000)}, 字面口径 {formatFen (execWageLiteralFen 6 600_000)}, 补丁口径 {formatFen (execWagePriorityFen 6 400_000 600_000)}"
  IO.println s!"    - 第31条临界期（行为后第 350 日申请）: 第 360 日受理可撤销={withinAvoidanceWindow 365 0 360}, 第 370 日受理可撤销={withinAvoidanceWindow 365 0 370}"
  IO.println ""
  IO.println "[6] 专题五：劳动与人事争议司法解释适用边界核验"
  let .needsCivilEvidence := CnLaw.Semantics.ThirdPartyWorkInjury.reviewRecognitionGround
      true .priorSuit ⟨none, none⟩
    | throw (IO.userError "应核实是否已向第三人起诉")
  IO.println "    - 以已向第三人起诉为由拒绝认定，案卷未载明起诉情况：须核实起诉事实。"
  let reviewMedical := fun paidFen =>
    CnLaw.Semantics.ThirdPartyWorkInjury.reviewPaymentRefusal true true
      ⟨some true, none⟩ (.medical 1_000_000 (some paidFen))
  for paidFen in [400_000, 0] do
    let .medical excepted balance := reviewMedical paidFen
      | throw (IO.userError "第八条第三款算例应进入医疗费审查")
    IO.println s!"    - 第三人致工伤并已被起诉，同一笔医疗费1万元。已付医疗费例外 {formatFen excepted}，待按待遇条件核验 {formatFen balance}。"
  IO.println s!"    - 解释（一）第 32 条（2025-09-01 仅第 1 款废止）: 8 月 31 日第 1 款={repr (interp1Article32ParagraphStatus 1 20250831)}, 9 月 1 日第 1 款={repr (interp1Article32ParagraphStatus 1 20250901)}, 第 2 款={repr (interp1Article32ParagraphStatus 2 20250901)}"
  IO.println s!"    - 解释（二）第 18 条继续履行工资（非双方均有过错 vs 双方均过错）: {repr (continuationWageDecision true true true false [41000, 39000, 42000])} vs {repr (continuationWageDecision true true true true [41000])}"
  IO.println s!"    - 解释（二）第 20 条时效抗辩（一/二审新证据 vs 再审未按前款提出）: {repr (limitationDefense (.firstOrSecondInstance true true))} vs {repr (limitationDefense (.retrial false))}"
  IO.println s!"    - 法释〔2026〕14号事业单位全日制学历教育服务期（费用上限抗辩 vs 违约金酌减）: {repr (publicEducationService true .educationIsTrainingClaimingFeeCap)} vs {repr (publicEducationService true .clearlyDisproportionatePenaltyReduction)}"
  IO.println ""
  IO.println "[7] 民事司法解释：过渡与赔偿示例（限定场景）"
  IO.println s!"    - 2026-06-29 已受理的建工一审，建工（二）过渡条款匹配：{constructionIIArt23 20260629}；道交（二）尚未终审的案件匹配：{trafficIIArt12 none}"
  IO.println s!"    - 建工价款优先范围 80 元、抵押 60 元，同一财产可分配 100 元（两项权利均已认定）：{repr (constructionMortgagePayments 10000 8000 6000)} 分"
  let machine : FloatingMortgageCase := ⟨1, .purchase, true⟩
  let seller : PriceClaim := ⟨1, .sellerMortgage, true, some ⟨10, some 102⟩⟩
  let financier : PriceClaim := ⟨1, .priceFinancierMortgage, true, some ⟨10, some 101⟩⟩
  let late := { financier with registration := some ⟨11, some 103⟩ }
  IO.println s!"    - 担保制度解释第57条：价款融资抵押权人第10日登记={art57FloatingPriority machine financier}，逾期一日={art57FloatingPriority machine late}"
  IO.println s!"      同一设备上出卖人和价款融资方的抵押均在第10日登记，融资方登记在先：融资方先受偿={art57ClaimOrder machine seller financier == some .claimant2}"
  IO.println s!"    - 道交受偿损失上限 100 元、已收到 60 元，新的 70 元给付请求：尚可计入受偿 {formatFen (remainingCappedPayment 10000 6000 7000)}"
  IO.println s!"    - 人身损害赔偿年限：60 岁 {personalInjuryYears 60} 年，61 岁 {personalInjuryYears 61} 年，75 岁 {personalInjuryYears 75} 年"
  IO.println ""
  IO.println "[8] 专题六：《公司法》（2023修订）资本制度、治理表决与法律责任核验"
  IO.println s!"    - 第214条第3款多轮转增底线（资本 100 万、公积金 80 万）: 单轮 55 万合法={reserveConversionValid 100 80 55}, 56 万合法={reserveConversionValid 100 80 56}; 多轮[20,20]合法={reserveConversionRoundsValid 100 80 [20, 20]}"
  IO.println s!"    - 第236/237条非破产清算分流（债务总计 100 万，资产 80 万）: 须转破产清算={art237MustApplyBankruptcy 80_000_000 { feesFen := 10_000_000, employeeFen := 30_000_000, taxFen := 10_000_000, debtFen := 50_000_000 }}"
  IO.println s!"    - 第265条第（二）项50%控股股东字面漏空: 49%={isControllingLiteral 49 100 true}, 50%={isControllingLiteral 50 100 true}, 51%={isControllingLiteral 51 100 true} | 补丁后 50%={isControllingPatched 50 100 true}"
  IO.println s!"    - 第252条未出资罚款区间倒挂（10 万元，精确整数交叉相乘/分取整）: 一般最低 {formatFen art252GeneralMinFen}, 情节严重最高 {formatFen (art252SeriousMaxFloorFen 10_000_000)} | 101分情节严重精确下限 {art252SeriousMinCeilFen 101} 分"
  IO.println s!"    - [排期观察] 第115条 vs 第159条排期窗口（第30日开会）: 第15日通知时第12日过户重叠={inRegisterFreezeLiteral 12 30}, 提前至第10日通知时第9日过户重叠={inRegisterFreezeLiteral 9 30}"
  IO.println s!"    - 第52条+第66条失权补缴（最大余数法）: [1,1,1]分100分={repr (backfillExactFen [1, 1, 1] 100)}, [0,1,1]分1分={repr (backfillExactFen [0, 1, 1] 1)}, [2,1,1]分2分={repr (backfillExactFen [2, 1, 1] 2)}"
  IO.println s!"    - 第15条第3款特定全员回避（含为实际控制人担保且全部股东受其支配）: 现行内部通过={art15GuaranteePasses 0 0 0}, 补丁一致书面同意={art15GuaranteePatched 0 0 0 true}"
  IO.println s!"    - 第152条授权资本股本占比（初始100股，假设动态两轮[50,75]）: 总股本={repr (applyDynamicTranches 100 [50, 75])}, 静态允许={authCapStaticValid 100 [50, 75]}"
  IO.println s!"    - 第116条股份公司无最低出席门槛（限定前提下1亿股中仅1股出席赞成2/3特别决议）: 通过={jscResolutionPasses true 100_000_000 1 1}"
  let generalVote : MeetingVotes := ⟨500, 300, 210⟩
  let classVote : MeetingVotes := ⟨100, 90, 59⟩
  let voteResult := fun (classRecord : Option MeetingVotes) =>
    match art146CapitalReductionVote (some generalVote) classRecord with
    | none => "资料不足或票数矛盾"
    | some true => "两场均达标"
    | some false => "未达标"
  IO.println "    - 第146条第1款，减资议案的股东会赞成表决权为 210/300。"
  IO.println s!"      * 类别股会议 59/90：{voteResult (some classVote)}；60/90：{voteResult (some { classVote with yes := 60 })}；缺少记录：{voteResult none}。"
  IO.println ""
  IO.println "[9] 专题七：《刑法》第69条：同次判决中数项普通有期徒刑的执行区间"
  for terms in [[180, 120, 119], [180, 120, 120]] do
    let some r := CnLaw.Semantics.CriminalLaw.art69FixedTermRange terms
      | throw (IO.userError "第69条审计算例的单项刑期超出模型范围")
    IO.println s!"    - 各罪宣告刑 {terms} 个月，合计 {terms.sum} 个月，可选 {r.lowerMonths} 至 {r.upperMonths} 个月"
  IO.println ""
  IO.println "[10] 《民法典》定金限额与救济择一核验（适用条件由外部法律判断确定）"
  let deposit := effectiveDepositFifthFen 1_000_000 300_000
  IO.println s!"    - 标的1万元、实际交付3000元: 有效定金 {formatFifthFen deposit}, 超额交付款 {formatFifthFen (excessFifthFen 1_000_000 300_000)}"
  IO.println s!"      * 收受方违约时有效定金部分双倍返还 {formatFifthFen (receiverDefaultReturnFifthFen 1_000_000 300_000)}，其中本金 {formatFifthFen deposit}；超额款另行处理"
  IO.println s!"    - 可赔损失2500元、可支持违约金3000元，分别选择的净救济（不含本金返还）:"
  IO.println s!"      * 定金条款 {formatFifthFen (chosenNetReliefFifthFen .deposit deposit 250_000 300_000)} / 违约金条款 {formatFifthFen (chosenNetReliefFifthFen .liquidatedDamages deposit 250_000 300_000)}，二者不得叠加"
  IO.println s!"    - 标的100.01元、交付20.01元: 精确有效定金 {formatFifthFen (effectiveDepositFifthFen 10_001 2_001)}（不规定不足一分的结算方法）"
  IO.println ""
  IO.println "[11] 《民法典》普通还款抵充核验（适用条件与合法余额已确认）"
  let debt : CnLaw.Semantics.ContractPayment.DebtAmounts := ⟨10_000, 20_000, 1_000_000⟩
  let some paid := CnLaw.Semantics.ContractPayment.statutoryAllocation true 100_000 debt
    | throw (IO.userError "第561条不足额给付算例应当适用")
  let left := CnLaw.Semantics.ContractPayment.remaining 100_000 debt
  IO.println "    - 第561条：费用100元、利息200元、本金1万元，还款1000元:"
  IO.println s!"      * 抵充费用 {formatFen paid.feesFen} / 利息 {formatFen paid.interestFen} / 本金 {formatFen paid.principalFen}"
  IO.println s!"      * 剩余本金 {formatFen left.principalFen}（静态余额下分次与合并付款的结果相同）"
  IO.println s!"    - 多付一分时，本笔未抵充余额 {formatFen (CnLaw.Semantics.ContractPayment.unappliedFen 1_030_001 debt)}；返还或其他抵充依据另行确定"
  let proportional := CnLaw.Semantics.ContractDebtAllocation.allocate .proportional 300_000 600_000 400_000
  IO.println s!"    - 第560条：两笔同顺位债务6000元、4000元，付3000元: {formatExactFen proportional.firstNum proportional.denominator} / {formatExactFen proportional.secondNum proportional.denominator}"
  let fractional := CnLaw.Semantics.ContractDebtAllocation.allocate .proportional 1 1 2
  IO.println s!"      * 余额1分、2分，付1分: {formatExactFen fractional.firstNum fractional.denominator} / {formatExactFen fractional.secondNum fractional.denominator}（不擅自舍入或分派尾差）"
  let designated := CnLaw.Semantics.ContractDebtAllocation.allocationFor true .designatedSecond false ⟨0, 0, 0⟩ ⟨1, 0, 0⟩ 100 100 100
  let unknown := CnLaw.Semantics.ContractDebtAllocation.allocationFor true .unspecified false ⟨0, 0, 0⟩ ⟨1, 0, 0⟩ 100 100 100
  let excess := CnLaw.Semantics.ContractDebtAllocation.allocationFor true .designatedSecond false ⟨0, 0, 0⟩ ⟨1, 0, 0⟩ 101 100 100
  IO.println s!"    - 合法指定第二债优先: {repr designated}；顺位未确认: {repr unknown}；指定超额: {repr excess}（none 表示待判断）"
  IO.println ""
  IO.println "[12] 《民法典》第278条业主共同决定的数量门槛"
  let ownersVote := uniformBallot 120 80 45
  IO.println "    - 已依法计数的120名等面积业主，80名有效参与、45名同意:"
  IO.println s!"      * 使用维修资金: {repr (numericalResult .useMaintenanceFunds ownersVote)}；筹集维修资金: {repr (numericalResult .raiseMaintenanceFunds ownersVote)}"
  IO.println s!"    - 80名参与、60名同意时，筹集维修资金: {repr (numericalResult .raiseMaintenanceFunds (uniformBallot 120 80 60))}"
  IO.println "    - some true/false 仅表示数量门槛满足/不满足，none 表示数字输入无效；不认定决议整体效力。"
  IO.println "[13] 专题九：民间借贷司法解释（第24–29条）借期与逾期利息、本金及利率上限"
  let plLpr := 345
  let plCap := lprCapBps plLpr
  let plPrincipal := 10_000_000
  let plComp := compoundAmountNum plPrincipal plCap 2
  let plSimp := simpleCapAmountNum plPrincipal plCap 2
  let .contemporaneousLpr fromDay rate := overdueInterest true (.agreed 0) .absent 21 30 300 plLpr
    | throw (IO.userError "应核对仅免借期利息时的逾期起算日与利率")
  IO.println s!"    - 仅免借期利息，未约定逾期利率，出借人已主张逾期违约责任。第30日核算，自第{fromDay}日起按 {rate} bps。"
  IO.println s!"    - 第25条 4倍LPR上限（1年期LPR=3.45%）: {plCap} bps (13.80%)"
  IO.println s!"    - 第26条砍头息本金还原（借据10万元预扣1万元）: 实付本金 = {repr (art26ActualPrincipalFen 10_000_000 1_000_000)} 分"
  IO.println s!"    - 第27条复利双约束（本金10万元、满额13.80%复利2期）: 第1款复利分子 = {plComp}, 第2款单利封顶分子 = {plSimp}, 最终支持 = {art27SupportedAmountNum plPrincipal plCap plLpr 2}（差额 1,904.40 元依法不予支持）"
  IO.println s!"    - 第29条逾期利率+违约金+其他费用总封顶（10%+5%+3% = 18%）: 受保护总费率 = {art29ProtectedTotalBps (some 1000) (some 500) (some 300) plLpr} bps | 仅逾期8%（其余none）= {art29ProtectedTotalBps (some 800) none none plLpr} bps"
  IO.println ""
  IO.println "[14] 《刑法》第70、71条：漏罪先并后减 vs 新罪先减后并（以原判既定执行刑为输入的整月模型）"
  let some o70Cap := CnLaw.Semantics.CriminalSentenceMerge.art70OmittedCrimeMerge 180 (some 120) 180
    | throw (IO.userError "第70条典型算例应当适用")
  let some o71Cap := CnLaw.Semantics.CriminalSentenceMerge.art71NewCrimeMerge 180 (some 120) 180
    | throw (IO.userError "第71条典型算例应当适用")
  IO.println s!"    - 原判15年已服10年另判15年 | 漏罪(第70条)总刑期 [{o70Cap.totalActualRange.lowerMonths}, {o70Cap.totalActualRange.upperMonths}] 月 vs 新罪(第71条)总刑期 [{o71Cap.totalActualRange.lowerMonths}, {o71Cap.totalActualRange.upperMonths}] 月"
  let some o70Inv := CnLaw.Semantics.CriminalSentenceMerge.art70OmittedCrimeMerge 240 (some 12) 180
    | throw (IO.userError "第70条35年跨档算例应当适用")
  let some o71Inv := CnLaw.Semantics.CriminalSentenceMerge.art71NewCrimeMerge 240 (some 12) 180
    | throw (IO.userError "第71条35年跨档算例应当适用")
  IO.println s!"    - 原判20年已服1年另判15年(35年跨档边界) | 漏罪(第70条)总刑期 [{o70Inv.totalActualRange.lowerMonths}, {o70Inv.totalActualRange.upperMonths}] 月 vs 新罪(第71条)总刑期 [{o71Inv.totalActualRange.lowerMonths}, {o71Inv.totalActualRange.upperMonths}] 月（按本口径，新罪累计总服刑上限低48个月）"
  IO.println ""
  IO.println "[15] 《民法典》第414条第1款：两笔抵押权清偿顺位与精确分配"
  let some earlierRegistered := distribute true 500_000 ⟨600_000, .registered 20⟩ ⟨400_000, .registered 10⟩
    | throw (IO.userError "第414条不同登记时间算例应当确定顺位")
  IO.println "    - 第一笔6000元在第20序号登记、第二笔4000元在第10序号登记，变价5000元:"
  IO.println s!"      * 第一笔 {formatExactFen earlierRegistered.firstNum earlierRegistered.denominator} / 第二笔 {formatExactFen earlierRegistered.secondNum earlierRegistered.denominator}（第二笔登记在先，先足额受偿）"
  let some bothUnregistered := distribute true 300_000 ⟨600_000, .unregistered⟩ ⟨400_000, .unregistered⟩
    | throw (IO.userError "第414条未登记抵押算例应当按比例分配")
  IO.println s!"    - 两笔均未登记，债权6000元、4000元，变价3000元: {formatExactFen bothUnregistered.firstNum bothUnregistered.denominator} / {formatExactFen bothUnregistered.secondNum bothUnregistered.denominator}"
  let fractionalMortgage := distribute true 1 ⟨1, .unregistered⟩ ⟨2, .unregistered⟩
  let tiedRegistration := distribute true 100 ⟨1, .registered 10⟩ ⟨2, .registered 10⟩
  IO.println s!"    - 未登记债权1分、2分，变价1分: {repr fractionalMortgage}；同刻登记: {repr tiedRegistration}（none 表示交回查明，不作任意排序）"
  IO.println "《民法典》第415/416/456条担保物权跨类竞合与超级优先权顺位"
  let spFloat := CnLaw.Semantics.SecurityPriority.SecurityRight.mortgage (some 50)
  let spDay10 := CnLaw.Semantics.SecurityPriority.SecurityRight.pmsi 100 (some 110)
  let spDay11 := CnLaw.Semantics.SecurityPriority.SecurityRight.pmsi 100 (some 111)
  let ord10 := CnLaw.Semantics.SecurityPriority.pairwisePriority spDay10 spFloat
  let ord11 := CnLaw.Semantics.SecurityPriority.pairwisePriority spDay11 spFloat
  IO.println s!"    - 同一动产、权利人资格及期限已核定且届满日不顺延；第50日浮动抵押(80万) vs 第100日交付价款抵押(60万)，变价100万元:"
  IO.println s!"      * 第110日(恰满10日)登记: {repr ord10}, 分配={repr (CnLaw.Semantics.SecurityPriority.distributeStrictPriority 100_000_000 60_000_000 80_000_000 ord10)}"
  IO.println s!"      * 第111日(晚1日)登记:   {repr ord11}, 分配={repr (CnLaw.Semantics.SecurityPriority.distributeStrictPriority 100_000_000 60_000_000 80_000_000 ord11)}"
  IO.println s!"    - 留置权 vs 第110日超级优先权: {repr (CnLaw.Semantics.SecurityPriority.pairwisePriority .lien spDay10)}"
  IO.println ""
  IO.println "《刑法》第78、81条减刑与假释最低实际执行刑期及禁止假释边界"
  IO.println s!"    - 原判15个月，二分之一为7.5个月；达到底线的第一个整月采样值={CnLaw.Semantics.CriminalCommutationParole.ceilHalfMonths 15}个月, 连减[4,5,6]后锁定={CnLaw.Semantics.CriminalCommutationParole.applyCommutationRounds 15 [4, 5, 6]}个月"
  IO.println s!"    - 暴力重罪假释10年红线: 119个月(已服60月)={repr (CnLaw.Semantics.CriminalCommutationParole.paroleStatutoryEligible ⟨.fixedTerm 119, some 60, false, true, false⟩)} vs 120个月(已服119月+最高法核准)={repr (CnLaw.Semantics.CriminalCommutationParole.paroleStatutoryEligible ⟨.fixedTerm 120, some 119, false, true, true⟩)}"
  IO.println ""
  IO.println "《民法典》第585–588条：同一合同下，裁决金额怎样影响救济选择"
  let ld : CnLaw.Semantics.LiquidatedDamagesAdjustment.LdAdjustmentInput :=
    ⟨some 25_000_000, 10_000_000, .decrease, true, false, some 13_000_000⟩
  let compareRemedy := fun choice input =>
    ((CnLaw.Semantics.LiquidatedDamagesAdjustment.chosenRemedyNetReliefFifthFen
      choice 100_000_000 20_000_000 ⟨true, true⟩ input).map formatFifthFen).getD "待裁决"
  IO.println "    - 标的100万元，实交定金20万元，罚则适用，实际损失10万元，约定违约金25万元。"
  IO.println s!"    - 如裁决支持13万元违约金，选择违约金得 {compareRemedy .liquidatedDamages ld}，选择定金得 {compareRemedy .depositClause ld}。"
  IO.println s!"    - 如裁决维持原约定，选择违约金得 {compareRemedy .liquidatedDamages {ld with awardFen := some 25_000_000}}。"
  IO.println "混合共同担保与保证期间（民法典第392、692–694条；担保制度解释第13、14、18条）"
  let split := art392Enforce 100_000_000 (some 60_000_000) 100_000_000
  IO.println s!"    - 100万元债务、60万元债务人物保：第三人承担 {formatFen split.fromThirdPartyFen}"
  let equalShare : Share := ⟨1, 2, by decide, by decide⟩
  let describe := fun (claim : ContributionDecision) => match claim with
    | .awarded amt => formatExactFen amt.numerator amt.denominator
    | .rejected => "不予支持"
    | .undetermined => "待核定"
  let byAgreement := art13Contribution split.fromThirdPartyFen (.agreedPaymentShare equalShare) (some 10_000_000)
  let byLaw := art14AssignedClaim .shareAsGuarantor split.fromThirdPartyFen (.proportionalLoss equalShare) (some 10_000_000)
  let assigned := art14AssignedClaim .enforceAsCreditor split.fromThirdPartyFen (.proportionalLoss equalShare) (some 10_000_000)
  IO.println s!"    - 代偿40万元、已查明不能追偿10万元：约定按实付额平分 {describe byAgreement}，法定按比例平分 {describe byLaw}，受让人以债权人身份请求担责 {describe assigned}"
  let deadline := effectiveGuaranteeEndDay 152 (some 180) none
  let firstActions : EnforcementHistory := ⟨.first 180, .first 181⟩
  IO.println s!"    - 约定第180日届满，当日起诉债务人、次日首次向保证人请求：一般保证 {repr (art693Timely .general 152 deadline firstActions)}，连带责任保证 {repr (art693Timely .jointAndSeveral 152 deadline firstActions)}"
  let timelyActions : EnforcementHistory := ⟨.first 179, .first 180⟩
  IO.println s!"    - 两种保证都及时行权，第260日一般保证拒绝权消灭：时效起算日分别为 {repr (art694StartDay .general 152 deadline timelyActions (some 260))} 与 {repr (art694StartDay .jointAndSeveral 152 deadline timelyActions (some 260))}"
  IO.println s!"    - 解释第18条：第三人承担40万元赔偿责任并追回10万元，债务人对同一债务所设物保仍有效：{repr (art18DebtorRecourse (.compensation 40_000_000) 10_000_000 true)}"
  let sharedRisk : CnLaw.Semantics.DoubleInsurance.Risk := ⟨1, 1, some ⟨1, .ownership⟩, 1⟩
  let insured : CnLaw.Semantics.DoubleInsurance.Portfolio :=
    ⟨[⟨1, sharedRisk, 80_000_000⟩, ⟨2, sharedRisk, 40_000_000⟩], 100_000_000, some 2⟩
  IO.println "《保险法》第56条第2、4款：普通财产保险，已核实两份独立有效保单及完整保险人名册，保险价值100万元，保额80万元和40万元，应赔60万元"
  match CnLaw.Semantics.DoubleInsurance.settle .ordinaryProperty .complete
      (some insured) (some 60_000_000) .statutoryDefault with
  | .statutory shares =>
    for (insurer, num) in shares.numerators do
      IO.println s!"    - 保险人 {insurer} 承担 {formatExactFen num shares.denominator}"
  | outcome => IO.println s!"    - {repr outcome}"
  IO.println "======================================================================"
