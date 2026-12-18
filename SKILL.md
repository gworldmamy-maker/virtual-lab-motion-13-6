---
name: virtual-lab-motion-13-6
description: 在 Windows 上用 LMS Virtual.Lab Motion 13.6 直接打开 CATIA 零件、装配和分析文件，建立或修改多体动力学分析，配置运动副、驱动与载荷，批量求解或检查 Motion 与 Amesim 联合仿真。提供原生脚本建模指引及已验证的命令行求解工具，无需 Computer Use。
metadata:
  version: '0.1.0'
---

# LMS Virtual.Lab Motion 13.6

使用 LMS Virtual.Lab Motion 作为 CAD 文档和多体动力学分析的宿主，通过 Motion 的原生脚本接口和求解器完成任务。Motion 脚本内的 `CATIA` 是该宿主提供的自动化对象。交付可编辑分析时应提供 `.CATAnalysis` 以及可解析的 CATIA 引用。交付批量求解时应提供实际使用的 `.LMSMotionSolverInput`、日志和结果文件。

## 按输入选择流程

- **CATIA 零件、装配或现有 CATAnalysis**：按 [在 Motion 中打开 CAD 并建模](references/catia-modeling.md) 在 Motion 内打开文件，确认装配实例、零件引用、固定件、预期自由度和载荷工况。已有分析时先看现有刚体、运动副、驱动和力，再按任务修改。
- **已有求解输入或要求重跑、扫参数**：读取 [求解和诊断](references/solver.md)。确认当前输入和依赖，准备运行副本，然后使用随附的 `scripts/Invoke-MotionSolver.ps1`。
- **Motion 与 Amesim 联调**：读取求解参考中的联合仿真条目，同时检查 Motion 实际求解输入、Amesim 接口和两侧同次运行日志。

## 验证和交付

测试环境中的独立求解路线已经在旋转机构上验证至 **5.0 s**。Motion 专用 CAA 接口和 XML 导入由 13.6 手册描述，测试环境中通过 Motion 脚本打开 CAD、生成新分析、写入运动副和载荷、保存并求解的自动化链路尚待验证。分别记录 Motion 打开模型、脚本读写模型和运行求解的证据。

对新建或修改的机构，复核运动副轴向与零位、驱动或载荷的单位和正负、机构预期自由度以及目标响应。以实际求解日志和结果核对终止时间。交付时给出实际文件及改动，标明需要用户核实的估算参数和仍待验证的步骤。
