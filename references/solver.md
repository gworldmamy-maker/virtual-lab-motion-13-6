# 求解和诊断

## 离线运行

测试环境中已实测的命令行入口为：

```text
<VirtualLab>\DynMotionSolver\execute\vlmotionslv.bat
```

入口脚本加载求解环境并调用对应位数的 `motionslv.exe`。将环境变量 `VL_MOTION_ROOT` 设为 VirtualLab 安装目录，或用 `-SolverLauncher` 指定启动脚本的完整路径。根目录的 `SolverBatch.bat` 和帮助中的远程队列 `batch_cli` 是另外的入口。单机直接运行优先使用上面的已验证入口。

1. 在单独的运行目录中准备 `.LMSMotionSolverInput` 及该工况依赖。检查求解输入中 `CURRENT_DIRECTORY`、外部归档、柔性体、曲线和联合仿真指向的位置。独立试跑可把副本中适用的目录记录改为运行目录，保持定宽字段、记录长度、编码和换行。保留源文件及其其他记录。需要修改具体元素时先查本地帮助中的 `SolverInputFile-*.htm` 结构说明，再核对对应记录和改动的参数单位。
2. 在 PowerShell 中调用技能目录内的脚本。建议每个工况有单独目录和简短的 ASCII 输入文件名，避免旧版批处理解析问题。

```powershell
& "<skill-dir>\scripts\Invoke-MotionSolver.ps1" -InputFile "D:\sim\run01\AnalysisCase.1.LMSMotionSolverInput"
```

3. 检查脚本返回的文件及 `.LMSMotionInfo`。脚本要求本次求解返回 0，日志有完成信息，且创建非空结果和信息文件。核对最后积分时间、自由度、步数与关键响应，再按任务要求解释。关闭或中断的运行可能留有部分文件，应根据日志同时检查终止原因和已推进的时间。
4. 测试所用输入是从现有旋转机构复制并改为在临时目录运行的 `.LMSMotionSolverInput`。计算至 5.0 s，最终 999 个积分步，生成了求解日志和结果文件。这个试跑覆盖命令行与独立求解。

## Motion 与 Amesim 联合仿真

- 在实际 `.LMSMotionSolverInput` 中定位耦合模块、通道绑定和对象名，拿当前 Amesim 归档与对应的 `modelinfo`、参数和信号实际值核对。检查时序、采样间隔、单位和方向。生成过曲线或表达式后，仍需核实分析元素当前引用的是哪一项。
- 外部控制中止时对照同次的 `.LMSMotionInfo` 和 Amesim 日志。根据本次证据判断外部文件路径、接口形状或许可功能。诊断时优先用隔离副本和短工况，核对两侧终止时间。独立 Motion 试跑只验证了独立求解。
