import CnLaw.Semantics.CivilCommercial.Contracts.WarehouseDamageNotice

/-!
# #1583 第912条合成验收回放

来源为 Issue https://github.com/lean-cn-law/lean-cn-law/issues/1583 的验收范围，
不是裁判文书、真实案件或对个案裁判的自动评分。
法源：`corpus/civil_code_contracts.md` 第912条；官方全文链接见导入模块。
外部时间轴位置10/11不表示一天之内必须通知；及时性认定由夹具明确给出。
-/

open CnLaw.Semantics.WarehouseDamageNotice

private def withNotice (r : Recipient) (time : Evidence Nat) (f : TimelinessFinding) : Case :=
  { sample with notification := .delivered r time f }

private def check (name : String) (actual expected : Report) : String × Bool :=
  (name, decide (actual = expected))

private def checks : List (String × Bool) := [
  check "存货人及时收到" (assess sample) ⟨.required, .qualified, .timely⟩,
  check "仓单持有人单独及时收到" (assess (sample (.direct .warehouseReceiptHolder)))
    ⟨.required, .qualified, .timely⟩,
  check "其他损坏同样触发" (assess { sample with discovery := .discovered .otherDamage (.known 10) })
    ⟨.required, .qualified, .timely⟩,
  check "发现已知但时间待核" (assess { sample with discovery := .discovered .deterioration .unknown })
    ⟨.required, .qualified, .discoveryTimeMissing⟩,
  check "已核定未发现" (assess { sample with discovery := .notDiscovered })
    ⟨.notTriggered, .qualified, .notAssessed⟩,
  check "发现事实缺证" (assess { sample with discovery := .unknown })
    ⟨.undetermined, .qualified, .notAssessed⟩,
  check "发现事实冲突" (assess { sample with discovery := .conflict })
    ⟨.conflict, .qualified, .notAssessed⟩,
  check "入库事实否定" (assess { sample with stored := .no })
    ⟨.notTriggered, .qualified, .notAssessed⟩,
  check "入库事实缺证" (assess { sample with stored := .unknown })
    ⟨.undetermined, .qualified, .notAssessed⟩,
  check "入库事实冲突" (assess { sample with stored := .conflict })
    ⟨.conflict, .qualified, .notAssessed⟩,
  check "无授权无关第三人" (assess (sample .unrelatedWithoutAuthority))
    ⟨.required, .unqualified, .notAssessed⟩,
  check "收件身份或授权未核" (assess (sample .unverified))
    ⟨.required, .unverified, .notAssessed⟩,
  check "收件身份材料冲突" (assess (sample .conflict))
    ⟨.required, .conflict, .notAssessed⟩,
  check "有效代收外部已归属于存货人" (assess (sample (.verifiedRepresentative .depositor)))
    ⟨.required, .qualified, .timely⟩,
  check "有效代收外部已归属于仓单持有人"
    (assess (sample (.verifiedRepresentative .warehouseReceiptHolder)))
    ⟨.required, .qualified, .timely⟩,
  check "已核定未通知不自动认定逾期" (assess { sample with notification := .notMade })
    ⟨.required, .notNotified, .notAssessed⟩,
  check "通知缺证或仅发出未证到达" (assess { sample with notification := .unverified })
    ⟨.required, .unverified, .notAssessed⟩,
  check "通知事实冲突" (assess { sample with notification := .conflict })
    ⟨.required, .conflict, .notAssessed⟩,
  check "相同时间但已核定迟延" (assess (withNotice (.direct .depositor) (.known 11) .late))
    ⟨.required, .qualified, .late⟩,
  check "及时性仍缺证" (assess (withNotice (.direct .depositor) (.known 11) .evidenceMissing))
    ⟨.required, .qualified, .evidenceMissing⟩,
  check "及时性尚待裁量" (assess (withNotice (.direct .depositor) (.known 11) .discretionPending))
    ⟨.required, .qualified, .discretionPending⟩,
  check "及时性认定相互冲突" (assess (withNotice (.direct .depositor) (.known 11) .conflict))
    ⟨.required, .qualified, .conflict⟩,
  check "通知时点缺证" (assess (withNotice (.direct .depositor) .unknown .timely))
    ⟨.required, .qualified, .noticeTimeMissing⟩,
  check "两个时点均缺证"
    (assess { withNotice (.direct .depositor) .unknown .timely with
      discovery := .discovered .deterioration .unknown })
    ⟨.required, .qualified, .bothTimesMissing⟩,
  check "发现时点材料冲突"
    (assess { sample with discovery := .discovered .deterioration .conflict })
    ⟨.required, .qualified, .conflict⟩,
  check "通知时点材料冲突" (assess (withNotice (.direct .depositor) .conflict .timely))
    ⟨.required, .qualified, .conflict⟩,
  check "同一事件的通知早于发现" (assess (withNotice (.direct .depositor) (.known 9) .timely))
    ⟨.required, .qualified, .conflict⟩,
  check "同一核定时间位置且外部认定及时" (assess (withNotice (.direct .depositor) (.known 10) .timely))
    ⟨.required, .qualified, .timely⟩,
  check "同一核定时间位置且外部认定迟延" (assess (withNotice (.direct .depositor) (.known 10) .late))
    ⟨.required, .qualified, .late⟩,
  check "较大时间差不由机器认定迟延" (assess (withNotice (.direct .depositor) (.known 10000) .timely))
    ⟨.required, .qualified, .timely⟩,
  check "时间原点零值可用"
    (assess ⟨.yes, .discovered .otherDamage (.known 0),
      .delivered (.direct .depositor) (.known 0) .timely⟩)
    ⟨.required, .qualified, .timely⟩,
  check "无授权第三人且发现时间待核"
    (assess { sample .unrelatedWithoutAuthority with discovery := .discovered .otherDamage .unknown })
    ⟨.required, .unqualified, .notAssessed⟩,
  check "时间缺证不覆盖显式相反认定"
    (assess { withNotice (.direct .depositor) .unknown .conflict with
      discovery := .discovered .deterioration .unknown })
    ⟨.required, .qualified, .conflict⟩,
  check "未发现且入库材料冲突仍保留冲突"
    (assess { sample with stored := .conflict, discovery := .notDiscovered })
    ⟨.conflict, .qualified, .notAssessed⟩
]

def main : IO UInt32 := do
  for (name, passed) in checks do
    unless passed do
      IO.eprintln s!"FAIL #1583: {name}"
      return 1
  IO.println s!"PASS #1583: {checks.length} synthetic Article 912 acceptance checks."
  return 0
