<p><img src="site/assets/logo.svg" height="40" alt="LEAN-CHINA-LAW 谕示裁定枢机"></p>

# 中国法律体系形式化建模与立法验证

[**在线阅读门户**](https://lean-cn-law.github.io/) | [**认识 Lean（原理导读）**](https://lean-cn-law.github.io/docs/about-lean.html) | [**第一期公众报告**](https://lean-cn-law.github.io/public/phase-1.html) | [**第一期研究报告**](https://lean-cn-law.github.io/research/phase-1.html) | [**第二期研究报告**](https://lean-cn-law.github.io/research/phase-2.html) | [**演进路线图**](https://lean-cn-law.github.io/docs/roadmap.html) | [**English**](README_EN.md)

[![CI](https://img.shields.io/github/actions/workflow/status/lean-cn-law/lean-cn-law/ci.yml?branch=main&label=CI)](https://github.com/lean-cn-law/lean-cn-law/actions/workflows/ci.yml)
[![Pages](https://img.shields.io/github/actions/workflow/status/lean-cn-law/lean-cn-law.github.io/pages.yml?branch=main&label=Pages)](https://lean-cn-law.github.io/)
[![Lean 4.36.0](https://img.shields.io/badge/Lean-4.36.0-181830.svg)](lean-toolchain)
[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-1854C0.svg)](LICENSE)

LEAN-CHINA-LAW 是**中国首个面向成文法体系的开源 Lean 4 形式化与机器验证项目**，旨在逐步为现行法律、行政法规与司法解释建立可机检的逻辑与数学模型，在法律适用与修订前发现隐蔽的计算断崖、条文盲区与逻辑冲突，并检验修法草案的完备性。

目前已完成第一期试点（v0.1，6 部权威文本、284 条）。第二阶段已贯通《民法典》七编及附则全部 1,260 条，并完成《公司法》《企业破产法》《刑法》总则重点规则与 32 件劳动及民事司法文本的专题核验。全库现有 **53 份现行语料（民法典分编、附则分列）、3,055 条编号条文 + 1 份无条号批复、915 处库内有效互引 + 1 处历史定位、120 个模型库及入口 `.lean` 文件（另有 1 个判例回放脚本）、910 条公开定理与 22 项登记发现**。上游主干在 `dbb68f9` 的核验数据及当时的在审工作见 [项目状态快照](docs/STATUS.md)，长期规划见 [演进路线图](docs/ROADMAP.md) 与 [第二期研究报告](https://lean-cn-law.github.io/research/phase-2.html)。

---

## 一、什么是 Lean 与法律形式化？为什么这件事至关重要？

- **什么是 Lean 4**：Lean 4 是数学与计算机科学前沿的**交互式定理证明器**（2026 年底，数学家 Levent Alpöge 与 Claude 基于 Lean 4 给出了约 1,700 万行、数日内即获社区机器验真的**黎曼猜想与广义黎曼猜想**完整形式化证明，并进一步推进 **abc 猜想**等数论难题的形式化）。普通软件测试只能检查抽样样例，大语言模型则存在概率幻觉；而 Lean 内核能从底层公理出发，一次性证明一条规则对**无穷多种输入永远成立**，或将藏在极窄临界缝隙（如“月薪多 1 元”）中的反例精准逼出。
- **什么是法律形式化与边界克制**：将官方成文法中的刚性算式、门槛、顺位与引用关系转译为精确的类型与函数，同时恪守法学“开放纹理（Open Texture）”边界——凡“情节严重”“合理期限”等需要法官衡平裁量的条文，显式标记为保留区，绝不让机器越界替代人工裁量。
- **LEAN-CHINA-LAW 的四层零信任架构**：① **权威语料防篡改层**（逐字收录国家法律法规数据库等官方原文 + SHA-256 指纹锁定）→ ② **规范骨架层**（内核证明全库编号连续与体内交叉引用全部有效：第一期基线 284 条 / 90 处互引，全库累计已达 3,055 条 + 1 份批复 / 915 处体内有效互引）→ ③ **精确算术语义层**（禁用浮点数，纯整数“分”/“月”与精确分数 `Frac` 建模，同时证明漏洞反例、正面守恒律与修法草案补丁）→ ④ **零依赖公理审计层**（纯 Lean 4.36.0、零 Mathlib、零 `sorry`/自定义公理，第一期 91 条基线及全库 910 条公开定理全部通过 `#print axioms` 审计）。
- **为什么是今天（大模型 × Lean 4 的历史窗口）**：大语言模型打破了过去三百年手工形式化法典的人力瓶颈，Lean 4 内核则以 100% 确定性消灭大模型幻觉。两者结合，首次让“为中国成文法体系建立立法事前风洞与可信法律 AI 确定性底座”成为可落地的开源基础设施。完整原理与三组交互演示详见 [**《认识 Lean：原理、架构与前景》**](https://lean-cn-law.github.io/docs/about-lean.html)。

---

## 二、这个项目能做什么？

简单来说，我们把中国现行法律里的硬性规则翻译成计算机能严格推演的逻辑代码，主要做四件事：

- **给法条做“全网体检”**：自动检查条文编号有没有跳号、法条之间互相引用有没有失效或过时、下位法有没有和上位法打架。
- **提前揪出隐蔽漏洞**：把条件、顺位、表决门槛和税费补偿公式交给数学证明器检查，找出人工很难察觉的程序死锁、规则盲区和“多赚 1 元反亏几十万”的算术断崖。
- **给修法草案做“事前演练”**：在法律修订或司法解释出台之前，先用数学证明检验修改方案能不能真正堵住漏洞，同时又不会误伤原本没问题的情形。
- **为法律 AI 打好可靠底座**：把机器能算清的硬规则和需要法官结合情理判断的弹性空间分开，让未来的法律 AI 算账不出错、引条不瞎编。

### 一个真实案例：大股东拒不出资被“踢出局”，守约股东却永远凑不够减资票

2023 年修订的《公司法》里有两条单独看都很合理的规定（见[《公司法》第 52 条、第 66 条原文](corpus/company_law.md#L259)）：

- **第 52 条第 2 款**：股东到期不交出资，公司发催缴通知后可以让他“失权”（丧失这部分股权）；丧失的股权必须在 6 个月内转让，或者“**相应减少注册资本并注销该股权**”，否则由其他守约股东按比例替他补缴。
- **第 66 条第 3 款**：有限责任公司要“**减少注册资本**”，必须经过代表**三分之二以上表决权**的股东表决通过。

两条合在一起看，漏洞立刻暴露出来：**法条没有写明，算表决权总数时要不要扣掉已经失权的股权。**

假设一名大股东认缴了 40% 股权却拒不出资，被公司依法通知失权，剩下的守约股东加起来只占 60% 表决权。如果按字面把失权股权继续留在分母里，哪怕全部守约股东 100% 投赞成票（60% 小于三分之二），减资注销的决议在逻辑上也永远通不过。如果 6 个月内找不到买家接盘，这笔本该由违约大股东承担的出资，反而会倒逼无辜的守约小股东按比例兜底。

借助 Lean 4，我们用数学方法严格证明了两件事（[查看 Lean 证明](CnLaw/Semantics/CompanyLaw.lean#L444)）：

- **死锁必然发生**：只要失权股权超过总表决权的三分之一、且未从分母中扣减，无论注册资本和持股比例怎么分配，守约股东全票赞成也永远过不了关。
- **补丁彻底有效**：只要司法解释或修法明确把已失权股权从表决权总数中剔除，对任意股权结构，全体守约股东一致同意就一定能顺利通过减资决议。

更多经机器验证的案例与修法建议，见[第二期研究报告](https://lean-cn-law.github.io/research/phase-2.html)。

---

## 三、从入门到深入：在线阅读导览

- **在线阅读门户**：[**https://lean-cn-law.github.io/**](https://lean-cn-law.github.io/)（支持中英双语切换及电脑、手机端阅读）
- **零基础入门**：[认识 Lean：什么是 Lean、法律形式化原理与系统架构](https://lean-cn-law.github.io/docs/about-lean.html)
- **公众报告系列**（面向广泛读者，通俗直观、图文并茂、多举生活算例）：
  - [第一期公众报告：《当数学证明走进成文法：三部民生法律的边界检视》](https://lean-cn-law.github.io/public/phase-1.html)
- **研究报告系列**（面向法学、立法与司法实务界，完整呈现形式化验证、修法建议草案对照与法条声明映射）：
  - [第一期研究报告：《劳动合同法、个人所得税法与民法典继承编的形式化验证与立法建议》](https://lean-cn-law.github.io/research/phase-1.html)（含[白皮书原稿](docs/findings-for-public.md)、[修法草案对照表](docs/amendment-proposals.md)、[法条映射索引](docs/legal-mapping.md)）
  - [第二期研究报告（v0.2）：《民法典全编、商事与刑法总则专题及司法解释核验》](https://lean-cn-law.github.io/research/phase-2.html)（涵盖《民法典》七编及附则、公司资本、破产重整、刑法总则、劳动与民事司法解释，以及可复现的边界搜索）
- **演进规划与治理档案**：
  - [项目现状与在审工作](docs/STATUS.md) · [项目决策记录](docs/decisions.md)
  - [演进路线图](https://lean-cn-law.github.io/docs/roadmap.html)（[Markdown 原稿](docs/ROADMAP.md)）
  - [多轮独立复核与收敛记录](https://lean-cn-law.github.io/docs/audit-log.html)（[Markdown 原稿](docs/audit-log.md)）
  - [参与共建与线索提交指南](https://lean-cn-law.github.io/docs/contributing.html)（[Markdown 原稿](CONTRIBUTING.md)）

---

## 四、参与共建

欢迎法学研究者、立法工作者、实务律师、财税与人力从业者，以及关注法律细节的读者通过以下方式参与：

### 方式一：提交线索与法学复核意见
- **发现法条漏洞或算例冲突**：使用[「法律漏洞线索模板」](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=legal-loophole.md)，写下涉及的法条、具体数字例子与修改建议即可（如涉及真实案件，请先匿名脱敏）。
- **对现有结论做“法学把关”**：如果某个问题已有最新司法解释回应，或属于立法有意留白，欢迎通过[「法条忠实性复核模板」](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=legal-review.md)指正。
- **推荐下一部纳入核验的法律**：通过[「新增法规提名模板」](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=new-statute.md)提名下一批法规。

### 方式二：借助 AI 助手参与共建
直接复制下方提示词发给您的 AI 助手（如千问办公、Workbuddy、豆包、DeepSeek Harness、Claude Code、Codex 或 Cursor）即可；如果您已有想补充的具体法条或想法，直接附在后面就行：

```text
请帮我参与开源项目 https://github.com/lean-cn-law/lean-cn-law 的共建。请先拉取仓库并阅读 AGENTS.md、docs/STATUS.md 和 docs/ROADMAP.md，避开已在审的工作，结合路线图主动为我挑一个高价值、可落地的增量贡献方向（例如补齐一部新法规的形式化验证、排查某条法条的边界逻辑，或复核已有发现），向我简单确认后按仓库规范完成修改、跑通全部核验并帮我提交 PR。
```

---

## 五、与其他开源项目的关系

- **[`lexifina/china-law`](https://github.com/lexifina/china-law)**：高质量保存了中国法律法规的历史修订版本，但其漏洞检测目录至今标注“尚未运行”。
- **[`lexifina/lean-us-law`](https://github.com/lexifina/lean-us-law)**：聚焦美国联邦法律体系的 Lean 4 形式化与漏洞分析。
- **[`laubeing-droid/legal-math-modeling`](https://github.com/laubeing-droid/legal-math-modeling)**：侧重基于 Mathlib 的抽象法理数学理论与律师办案 AI 工具栈。
- **本项目（LEAN-CHINA-LAW）**：聚焦**轻量纯 Lean 4（零 Mathlib）的现行中国成文法逐字原文核验、具体漏洞证明、修法草案事前验证与面向公众和立法界的双轨报告**，并在底层数据格式上兼容 `china-law` 生态，便于向《民法典》全编、《公司法》《破产法》《刑法》持续扩展。

---

## 六、常见问题（Q&A）

**Q1：像“公序良俗”“情节严重”这类模糊概念，机器怎么判断？平时看着很清楚的词，遇到新案子不也可能变模糊吗？**

我们绝不让机器替法官判断“什么算违背公序良俗”。遇到这类弹性概念时，代码里只留出一个空白接口，现实中到底算不算，完全交给人来认定；但只要法官给出“是”或“否”的结论，后面该怎么走（比如合同无效、财产返还、和其他条款怎么衔接），机器就能严格检查逻辑通不通。

另外，我们也知道再普通的词在极端新案子里都可能产生歧义（比如历史上著名的“番茄算蔬菜还是水果”之争），靠一张词表不可能提前穷举。因此仓库里的模糊词清单只是基础提示，在具体建模时，所有现实定性一律留作外部输入，机器只检查定性之后的推演和计算（详见 [相关讨论 #20](https://github.com/lean-cn-law/lean-cn-law/issues/20)）。

**Q2：怎么保证 Lean 代码忠实于自然语言法条？如果翻译漏了前提，把正常条文误报成漏洞怎么办？**

这是整个项目最难解决的问题。拿黎曼猜想来说，可以把它的命题和形式化陈述放在一起，请人核对两者说的是不是同一件事。面对成千上万条成文法，逐条请人审查 Lean 代码的工作量就很大了。法条还常有隐含前提，需要结合司法解释和立法原意来读。

所以我们采取**漏斗式把关**。先让 AI 交叉检查翻译，再把模型中找到的反例、算术断崖或冲突引用列出来，附上法条、建模前提和可复现的证明。这样，法学专家和开源社区可以把精力放在具体问题上：这个场景在实务中成立吗？是法条确有需要改进的地方，还是我们翻译时漏掉了前提？

比如《民法典》第 1121 条的同时死亡推定，初版模型只看一方有没有其他继承人。读者指出，这句话要把双方放在一起读。这个意见可以直接拿来查代码：补上对另一方的判断，再看原来的“双方都被推定先死”还能不能推出。复核过程见 [#19](https://github.com/lean-cn-law/lean-cn-law/issues/19)，修订稿见 [#25](https://github.com/lean-cn-law/lean-cn-law/pull/25)。

**Q3：这个项目能用来“自动判案”，或者检查过去的判决书对不对吗？**

不能，我们也不打算做这个。真实判案涉及证据采信、事实认定、情理衡平和法官裁量，远远超出纯规则推演的范围。这个项目只盯着**法律条文本身**——检查法条内部有没有逻辑矛盾、遗漏分支、算错账或过时引用，服务于科学立法和法学研究。不过，在第三阶段的深度复核里，我们会引入指导性案例、人民法院案例库和公开脱敏判决书来**反向校准我们的法条建模**（修正写得太死的误报），并实证核查同一条文边界在实务中是否真的引发了“同案不同判”。

**Q4：这套方法只适合中国这样的大陆法系吗？英美等普通法系行不行？**

只要有成文法，就能用这套方法，区别只是发挥作用的范围不同。法律推理可以分成两步：第一步是“这条规则适用于眼前这个案子吗？”，第二步是“如果适用，能推出什么结论？”。在普通法系里，第一步很依赖过往判例，但第二步依然可以交给机器严格检验，照样能筛查成文法的逻辑和算术漏洞——事实上，我们一开始就是受到美国联邦法律项目 [`lexifina/lean-us-law`](https://github.com/lexifina/lean-us-law) 的直接启发。

**Q5：宪法、法律、行政法规、地方性法规之间的效力高低和冲突，也能检查吗？**

非常适合。中国《立法法》规定的上下位法效力关系，本身就是一套非常清晰的层级规则，特别适合用逻辑代码来表达。我们已经在底层加入了基础的位阶检查，接下来会把《立法法》和更多层级法规纳入进来，做跨法冲突扫描。

**Q6：我既不懂 Lean 也不懂编程（或者我不懂法律），也能参与吗？**

完全可以。懂法律的朋友可以帮我们把关法条理解、挑出误报、提名值得检查的新法规；懂编程或数学的朋友可以写解析脚本和证明；就算两者都不熟，直接复制上面“参与共建”里的那段话发给你的 AI 助手，就能轻松迈出第一步。

---

## 七、贡献者、版权协议与免责声明

本项目由开源社区平等共建，衷心感谢每一位参与形式化建模、法学复核、问题反馈与法规清单核对的贡献者（以下按 GitHub 用户名顺序自动同步，完整动态名单见 [GitHub Contributors](https://github.com/lean-cn-law/lean-cn-law/graphs/contributors)）：

<!-- contributors:start -->
<table>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/alan-yahya">
        <img src="https://avatars.githubusercontent.com/u/67372285?v=4&amp;s=96" width="64" height="64" alt="alan-yahya" /><br />
        <sub><b>@alan-yahya</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/alexfanzong">
        <img src="https://avatars.githubusercontent.com/u/252719942?v=4&amp;s=96" width="64" height="64" alt="alexfanzong" /><br />
        <sub><b>@alexfanzong</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/asecond001">
        <img src="https://avatars.githubusercontent.com/u/45568874?v=4&amp;s=96" width="64" height="64" alt="asecond001" /><br />
        <sub><b>@asecond001</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Athanasy-uni">
        <img src="https://avatars.githubusercontent.com/u/72398914?v=4&amp;s=96" width="64" height="64" alt="Athanasy-uni" /><br />
        <sub><b>@Athanasy-uni</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/congwen-dotcom">
        <img src="https://avatars.githubusercontent.com/u/319395646?v=4&amp;s=96" width="64" height="64" alt="congwen-dotcom" /><br />
        <sub><b>@congwen-dotcom</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/crazywoola">
        <img src="https://avatars.githubusercontent.com/u/100913391?v=4&amp;s=96" width="64" height="64" alt="crazywoola" /><br />
        <sub><b>@crazywoola</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/jiashenggu">
        <img src="https://avatars.githubusercontent.com/u/32376856?v=4&amp;s=96" width="64" height="64" alt="jiashenggu" /><br />
        <sub><b>@jiashenggu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/LianghongMo">
        <img src="https://avatars.githubusercontent.com/u/119024240?v=4&amp;s=96" width="64" height="64" alt="LianghongMo" /><br />
        <sub><b>@LianghongMo</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/maix00">
        <img src="https://avatars.githubusercontent.com/u/59402841?v=4&amp;s=96" width="64" height="64" alt="maix00" /><br />
        <sub><b>@maix00</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/mengmengjiang1999">
        <img src="https://avatars.githubusercontent.com/u/37472162?v=4&amp;s=96" width="64" height="64" alt="mengmengjiang1999" /><br />
        <sub><b>@mengmengjiang1999</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/messyqokee">
        <img src="https://avatars.githubusercontent.com/u/59786486?v=4&amp;s=96" width="64" height="64" alt="messyqokee" /><br />
        <sub><b>@messyqokee</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Nimm0ny">
        <img src="https://avatars.githubusercontent.com/u/256015767?v=4&amp;s=96" width="64" height="64" alt="Nimm0ny" /><br />
        <sub><b>@Nimm0ny</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Penryn-wu">
        <img src="https://avatars.githubusercontent.com/u/317384188?v=4&amp;s=96" width="64" height="64" alt="Penryn-wu" /><br />
        <sub><b>@Penryn-wu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/picasso250">
        <img src="https://avatars.githubusercontent.com/u/1884104?v=4&amp;s=96" width="64" height="64" alt="picasso250" /><br />
        <sub><b>@picasso250</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/scruple2026">
        <img src="https://avatars.githubusercontent.com/u/281195729?v=4&amp;s=96" width="64" height="64" alt="scruple2026" /><br />
        <sub><b>@scruple2026</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/Sierror0908">
        <img src="https://avatars.githubusercontent.com/u/168181687?v=4&amp;s=96" width="64" height="64" alt="Sierror0908" /><br />
        <sub><b>@Sierror0908</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/taohuang1998th-droid">
        <img src="https://avatars.githubusercontent.com/u/269095561?v=4&amp;s=96" width="64" height="64" alt="taohuang1998th-droid" /><br />
        <sub><b>@taohuang1998th-droid</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/tongkeliu">
        <img src="https://avatars.githubusercontent.com/u/119164437?v=4&amp;s=96" width="64" height="64" alt="tongkeliu" /><br />
        <sub><b>@tongkeliu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/weartem13">
        <img src="https://avatars.githubusercontent.com/u/146886523?v=4&amp;s=96" width="64" height="64" alt="weartem13" /><br />
        <sub><b>@weartem13</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/WenjieChenfromChina">
        <img src="https://avatars.githubusercontent.com/u/159882841?v=4&amp;s=96" width="64" height="64" alt="WenjieChenfromChina" /><br />
        <sub><b>@WenjieChenfromChina</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/xueli142">
        <img src="https://avatars.githubusercontent.com/u/186011366?v=4&amp;s=96" width="64" height="64" alt="xueli142" /><br />
        <sub><b>@xueli142</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/YinkaiYu">
        <img src="https://avatars.githubusercontent.com/u/104674783?v=4&amp;s=96" width="64" height="64" alt="YinkaiYu" /><br />
        <sub><b>@YinkaiYu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Zhen1999">
        <img src="https://avatars.githubusercontent.com/u/64884652?v=4&amp;s=96" width="64" height="64" alt="Zhen1999" /><br />
        <sub><b>@Zhen1999</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/zhoukirk">
        <img src="https://avatars.githubusercontent.com/u/197412012?v=4&amp;s=96" width="64" height="64" alt="zhoukirk" /><br />
        <sub><b>@zhoukirk</b></sub>
      </a>
    </td>
  </tr>
</table>
<!-- contributors:end -->

- **开源协议**：本项目代码、验证模型与研究文档采用 **Apache License 2.0**（详见 [`LICENSE`](LICENSE)）；`corpus/` 目录内收录的中国法律法规与司法解释原文依据《中华人民共和国著作权法》第五条第（一）项属于公有领域文件（详见 [`NOTICE`](NOTICE)）。
- **免责声明**：本项目全部内容仅用于立法技术研究、法学教育交流与公共讨论，**不构成任何具体案件、劳动争议、遗产分配或税务申报的正式法律意见、律师建议、税务筹划方案或司法裁判依据**。现实个案请结合全部证据材料、最新有效规定与专业律师、税务师意见处理。

## 八、Star History

[![GitHub Star 数量随时间的变化](https://api.star-history.com/svg?repos=lean-cn-law/lean-cn-law&type=Date)](https://www.star-history.com/#lean-cn-law/lean-cn-law&Date)
