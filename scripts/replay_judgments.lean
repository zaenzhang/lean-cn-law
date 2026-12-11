import CnLaw.Semantics.PrivateLending
import CnLaw.Semantics.DoubleInsurance
import CnLaw.Semantics.ThirdPartyWorkInjury

/-!
六件公开裁判的争点复测。仓库根目录执行 `lake build`，再执行
`lake env lean --run scripts/replay_judgments.lean`。输出逐项对照模型和裁判；
若可比较的争点有差异，返回 1。金额用分，利率用基点，日期用 YYYYMMDD 比较先后。
本文件没有修改模型，也不核算未披露的事实。所引一审文书仅用于核对其记载的裁判结果。
-/

open CnLaw.Semantics.PrivateLending CnLaw.Semantics.DoubleInsurance
open CnLaw.Semantics.ThirdPartyWorkInjury

private def compareResult {α : Type} [DecidableEq α] [Repr α]
    (label : String) (actual expected : α) : IO Bool := do
  let agrees := decide (actual = expected)
  let status := if agrees then "一致" else "差异"
  IO.println s!"[{status}] {label}  模型={repr actual}  裁判={repr expected}"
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
-- 按欠条事实录入 rateUnresolved，避免把法院的最终定性提前作为模型输入。
-- 两函数在本输入下对合同成立日 LPR 的任意取值均给出相同结果。
-- https://zh.wikisource.org/wiki/张某文与李某玉民间借贷纠纷一审民事判决书
private def changle (formationLpr : Nat) : TermInterestDecision × OverdueDecision :=
  (termInterest true true .rateUnresolved formationLpr,
   overdueInterest true .rateUnresolved .absent 20220702 20221024 370 formationLpr (some true))

example (formationLpr : Nat) : changle formationLpr = changle 380 := rfl

-- 德惠市法院（2022）吉0183民初1869号。两份家庭财产保单均承保这位房主的房屋。
-- 只把房屋的保险价值与房屋的保额放入同一组。法院另用多项目合计保额分摊含鉴定费的损失。
-- https://zh.wikisource.org/wiki/吉林省德惠市人民法院（2022）吉0183民初1869号民事判决书
private def dehui : IO Bool := do
  let house : Risk := ⟨1, 1, 1, 1⟩
  let facts : Portfolio := ⟨[⟨1, house, 11_000_000⟩, ⟨2, house, 5_500_000⟩], 11_967_733⟩
  let qualifies ← compareResult "德惠：房屋分项构成重复保险" (decide (Qualifies facts)) true
  -- 判决采用的总损失及权重。此处独立算到分，不把房屋价值冒充整个组合的价值。
  let denominator := 156_000 + 82_000
  let amountFen := (13_228_533 * 156_000 + denominator / 2) / denominator
  IO.println s!"    多项目赔款按裁判公式独立复算：{amountFen} 分（主文 8670803 分）"
  return qualifies && amountFen == 8_670_803

-- 上海金融法院（2025）沪74民终147号。以下编号只编码相同／不同。
-- 设备业主和搬运商分别投保。同一套传输腔室、同一所有权利益、同一事故。
-- 法院认定两单对这套设备均为足额保险，单份保额等于其保险价值。
-- https://www.hshfy.sh.cn/shfy/web/flws_view.jsp?pa=adGFoPaOoMjAyNaOpu6Y3NMPx1tUxNDe6xSZ3c3hoPTIPdcssz
private def shanghai : IO Bool := do
  let ownerPolicy : Risk := ⟨1, 1, 1, 1⟩
  let moverPolicy := { ownerPolicy with policyholder := 2 }
  let valueFen := 1_645_413_000
  let facts : Portfolio := ⟨[⟨1, ownerPolicy, valueFen⟩, ⟨2, moverPolicy, valueFen⟩], valueFen⟩
  -- 对法院实际用于分摊的两份保单执行结算入口。两单均有分摊条款及免赔约定；
  -- 判决区分定损、免赔和保险人间追偿，所以此处不输入未经区分的应赔总额。
  let route := settle .ordinaryProperty .complete (some facts) none .otherAgreement
  IO.println s!"    上海：名册有效={validLedger facts}，结算入口={repr route}"
  return ← compareResult "上海：是否构成重复保险" (decide (Qualifies facts)) true

-- 枣庄市市中区法院行政庭公开的工伤医疗费用案。公开稿未列行政案号。
-- 家属已起诉第三人，经办机构援引该诉讼拒付。部分医疗费已实际支付，案情未给出
-- 审核后的逐笔账单分配。法院责令在60日内审核并支付，未直接判给主张的具体金额。
-- 对任意账单数额验证“实付分配待核”这一项；程序判令超出模型输出范围。
-- https://www.sdcourt.gov.cn/lymyfy/402927/402917/8654149/2022071909190033451.pdf
example (billFen : Nat) (receipt : Option Bool) :
    reviewPaymentRefusal true true ⟨some true, receipt⟩ (.medical billFen none) =
      .needsPaymentEvidence := rfl

-- 金川县法院（2021）川3226行初9号。经办机构依据已获民事赔偿对伤残待遇补差，
-- 其核定理由与“已经起诉第三人”不同。法院撤销核定表并责令重新核定、支付。
-- https://zh.wikisource.org/wiki/刘福蕾、金川县社会保险事务中心民政行政管理(民政)行政一审行政判决书
private def jinchuan (suit : Option Bool) : PaymentRefusalReview :=
  reviewPaymentRefusal true false ⟨suit, some true⟩ .nonmedical

example (suit : Option Bool) : jinchuan suit = .outsideParagraph := rfl

def main : IO UInt32 := do
  let a ← suzhou
  let b ← compareResult "长乐：缺计息单位时的借期内及逾期请求" (changle 380)
    (.unsupported, .contemporaneousLpr 20220702 370)
  let c ← dehui
  let d ← shanghai
  IO.println "[部分核对] 枣庄：逐笔已付金额不明时待核；上方任意账单金额的证明已通过。"
  IO.println s!"[范围核对] 金川：{repr (jinchuan none)}；模型未评价按民事赔偿扣减伤残待遇。"
  return if a && b && c && d then 0 else 1
