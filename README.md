# LMS Virtual.Lab Motion 13.6 · Codex Skill

**技能版本 v0.1.0** · **适用软件 LMS Virtual.Lab Motion 13.6（Windows x64）** · [MIT](LICENSE)

这个中文技能帮助 Codex 在 Motion 中检查 CATIA 装配、规划多体动力学模型，并用 PowerShell 调用原生求解器。建模流程以 Motion 为宿主，无需另行启动 CATIA 或使用 Computer Use。

## 功能与验证范围

| 任务 | v0.1.0 提供的内容 |
| --- | --- |
| 运行已有求解输入 | 可执行脚本。旋转机构算例已跑至 5.0 s，生成信息文件和结果文件。脚本检查退出码、完成消息及文件大小，并在已有同名输出时停止。 |
| 从 CAD 建立分析 | 提供刚体分组、运动副轴向、载荷作用点、驱动和约束检查方法，以及 Motion 13.6 接口索引。从装配自动生成和保存可编辑分析的完整流程尚未验证。 |
| Motion 与 Amesim 联合仿真 | 提供通道绑定、单位、时序和两侧日志的排查步骤。联合仿真需按具体项目验证。 |

## 安装

准备好 Git、PowerShell、Codex 以及已安装并具备求解许可的 Motion 13.6。以下命令将指定版本安装到用户技能目录。将示例路径改为包含 `DynMotionSolver` 的实际安装目录。

```powershell
$codexDir = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $env:USERPROFILE '.codex' }
$skill = Join-Path $codexDir 'skills\virtual-lab-motion-13-6'
git clone --branch v0.1.0 --depth 1 https://github.com/gworldmamy-maker/virtual-lab-motion-13-6.git $skill
$env:VL_MOTION_ROOT = 'D:\Apps\VirtualLab'
```

环境变量在当前 PowerShell 会话生效。在其他会话中也可以直接告诉 Codex 安装目录，或向脚本传入 `-SolverLauncher` 指定 `vlmotionslv.bat` 的完整路径。

## 调用

在 Codex 新会话中输入以下请求，替换为实际文件路径和工况。

> 用 $virtual-lab-motion-13-6 查看总装.CATProduct，判断固定件和运动件，列出转动副轴线、载荷作用点和还需要确认的参数。

> 用 $virtual-lab-motion-13-6 在独立目录运行 AnalysisCase.1.LMSMotionSolverInput，核对终止时间、自由度和积分步数。

也可以直接调用脚本。先在新目录准备好输入副本和依赖，检查输入中的工作目录以及外部文件路径。输入文件名使用英文字母、数字、点、下划线和连字符，以字母或数字开头。

```powershell
& "$skill\scripts\Invoke-MotionSolver.ps1" -InputFile 'D:\sim\run01\AnalysisCase.1.LMSMotionSolverInput'
```

脚本在输入文件所在目录运行，返回求解日志、结果文件路径以及日志中可提取的最终时间。详见[建模说明](references/catia-modeling.md)和[求解与诊断](references/solver.md)。

## 许可

MIT 许可适用于本仓库的脚本与说明。本项目为独立社区工具。Motion 软件、厂商手册、商业许可证及工程模型需另行准备。
