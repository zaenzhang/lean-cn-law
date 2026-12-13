# #2042 实验记录：结果少一条、数值差一分、文件被清空，怎样查出来？

**结论**　仅靠报表内部一致性无法区分这三类变动。用固定输入重新计算预期结果，先比唯一标识，再比相同标识下的内容。固定输入本身需要有独立来源。以下均为隔离的故障注入实验，没有发现主干产物遭到改写。

## 看数据

| 场景 | 对照 | 实测 | 覆盖边界 |
|---|---|---|---|
| 单独删去一条，并重算统计 | 36 条发现 | 每条各删一次，36/36 被身份对账发现 | 全部单删试验对比重跑集合，只有代表样本重渲染后另跑离线检查 |
| 保持 ID 不变，改一个见证字段 | 36 条、8 类发现 | 260/260 被内容对账发现 | 说明与重跑值不同，不能推出每个替代值都不可行 |
| 清空语义复核清单 | 1,192 条按已提交判定应保留 148 + 245 = 393 条 | 空清单报缺失，父文件一起清空也被拒绝 | 另取 712 条全部已排除的记录，确实期望为空时通过 |
| 只改排列顺序 | 输出内容未变 | 两种清单均通过集合对账 | 发布时逐字节比对仍对排序敏感 |
| 维持条数替换 ID、重复 ID、同 ID 改内容 | 条数可相等 | 分别报告身份、重复、内容不符 | 每个数据源单独检查 |

[296 次逐条明细 CSV](mutations.csv) · [完整云端 JSON](evidence.json) · [金额边界 JSON](minimum.json) · [上一轮 36 组中文对照 CSV](controls.csv) · [上一轮原始 JSON](results-cloud.json)

CSV 中删除行没有前后数值。JSON 的 `offline: []` 表示 #2046 的离线检查返回零项错误，`offline: null` 表示该例没有调用离线检查。各组存在重叠，请勿相加当作独立样本量。

## 为什么 101 分可行，仍不能写成最小值？

仅针对记录 `5ae7d687730c` 的既有模型，变量为整数分，条件为 `x ≥ 100` 且 `10x < 50,000,000`。独立检查先判断给定值能否满足条件，再让 Z3 寻找严格更小的解。只有“当前可行且不存在更小解”才能宣称最小。以下是计算模型测试，不是对法律含义作裁断。

| 候选值（分） | 满足条件 | 是最小值 |
|---|---|---|
| 0、1、99 | 否 | 否 |
| 100 | 是 | 是 |
| 101、4,999,999 | 是 | 否 |
| 5,000,000、5,000,001 | 否 | 否 |

## 如何复现

运行环境为 GitHub Actions Ubuntu，Z3 4.15.4。主干为 `d3f8cb27fe1615457c188b341a5dfe42ee421fc2`，离线检查采用 #2046 的 `d9eeec9d`。在此 fork 的本次数据提交下执行，保留完整历史，准备好固定版本的公开镜像。

```bash
python3 -m pip install -r scripts/search-requirements.txt
git clone --no-checkout https://github.com/lexifina/china-law.git ../law-2042
git -C ../law-2042 checkout --detach 8cfb75cfc5f3fb8a27e225d57c8d5203f5c9c90f
python3 -B replay_2042.py ../law-2042
python3 -B minimum_2042.py
```

[全国重跑脚本](../../replay_2042.py) · [边界脚本](../../minimum_2042.py) · [首次全量重跑](https://github.com/zaenzhang/lean-cn-law/actions/runs/49180401988) · [带明细重跑](https://github.com/zaenzhang/lean-cn-law/actions/runs/49180651548) · [独立金额验证](https://github.com/zaenzhang/lean-cn-law/actions/runs/49180496855) · [上一轮运行](https://github.com/zaenzhang/lean-cn-law/actions/runs/49179416344) · [上一轮脚本及独立版本](https://github.com/zaenzhang/lean-cn-law/blob/c8a3a18296bdcbe713124ebb6cbe32f27edb3586/compare_2042.py)

重跑从固定镜像加载 300 部、23,258 条或正文、37,894 款。三份正式产物 JSON、CSV 和 Markdown 均逐字节一致。重跑调用现有求解器生成逻辑，能核验可复现性，仍可能与原生成器共享实现偏差。独立约束只覆盖上述一种最小值声明。语义复核按上游既有判定重新筛选，未重新进行人工或模型复核。所有脚本仅用于实验，未接入上游 CI。
