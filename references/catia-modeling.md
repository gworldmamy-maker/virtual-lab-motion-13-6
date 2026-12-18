# 在 Motion 中打开 CATIA 模型并建立分析

## 启动 Motion 并打开模型

将 `<VirtualLab>` 和 `<Virtual.Lab OLH 13.6>` 分别替换为软件和帮助文档的安装目录。直接使用 **LMS Virtual.Lab Motion 13.6**。

- 启动脚本 `<VirtualLab>\VlStart.bat`。该脚本通过 `catstart` 加载 `LMS.Virtual.Lab.13.6` 环境并启动 Motion。
- Motion 主程序 `<VirtualLab>\win_b64\code\bin\LMSVirtualLab.exe`。需要启动新实例时使用上述脚本，以加载安装环境。
- 在 Motion 内用文件打开功能加载顶层 `.CATProduct`、单独的 `.CATPart` 或已有 `.CATAnalysis`。对于脚本调用，在已确认是 Motion 的宿主中用 `CATIA.Documents.Open(...)` 并检查返回文档及装配实例。通过文件关联双击可能拉起独立 CATIA，应明确选择 Motion。
- 对仅打开或查看的任务，核对零件链接、装配树和目标几何即可。需要创建机构时，在 Motion 的 Mechanism Design 工作台建立分析，或用其自动化接口生成和保存。

## 找到正确的输入和物理定义

1. 从项目中定位顶层 `.CATProduct` 和实际引用。考虑多层子装配及同一零件文件的多个实例。装配中可见的 CAD 约束、轴、圆柱面与孔位可作为推断运动副的依据。
2. 从实际工作原理确定地面、刚体分组和相对自由度。把转动副、移动副、固定约束或其他副的两端绑定到正确的装配实例。核对全局与局部坐标变换，并用已知姿态检查轴向及位移或角度符号。依据装配和任务选择合适的细化程度。
3. 根据工况建立驱动、外力、力矩或弹簧阻尼。定位施力刚体、作用点、方向、参考坐标系与时间规律。检查质量、质心和惯量的来源，写明采用的材料。几何无法确定的力幅、材料、摩擦、刚度或阻尼，采用用户给定值或有依据的暂定试算值，明确记录来源和适用范围。缺少信息而无法建立有物理意义的工况时，只询问影响该工况的内容。
4. 新建分析和探索性修改宜在可解析引用的项目副本中进行。复制嵌套装配时保留相对结构，检查绝对链接和同名实例。保存后确认分析仍引用预期零件，再生成求解输入、试跑并检查自由度、位置或角度、载荷方向和约束反力。

## Motion 13.6 自动化入口

以下 CATIA/CAA 接口由 Motion 宿主提供，可供 Motion 宏调用。`CATIA` 对象名来自共同的自动化框架。本地帮助根目录如下。

```text
<Virtual.Lab OLH 13.6>\OnLineHelp\English\online
```

优先读帮助根目录中的这些页面和对象。

- `mot-mech/ScriptingandAutomation.htm` 说明 Motion 的 CATIA/CAA 宏、脚本和原生扩展。
- `mot-mech/Automation-MotionElementAttributes.htm` 列出刚体、运动副、力、驱动和分析设置的属性。按相应元素核对类名、参数、附件和单位再编写脚本。
- `VLDoc/generated/interfaces/LMSDynMiscellaneousInterfaces/interface_DynMotion_49972.htm` 记录 `CATIA.GetItem("LMSDynMotion")` 和 `DynMotion.CreateNewDocumentFrom`。在副本上验证参数形式及返回的文档类型。
- `VLDoc/generated/interfaces/LMSDynImportInterfaces/interface_DynImportManager_40200.htm` 记录 `CATIA.GetItem("LMSDynImportManager")` 和 `ConvertProductToMultipleBodies`。有刚性子装配时，应先确定刚体分组再选择创建方式。
- `VLDoc/generated/interfaces/LMSDynElementInterfaces/interface_DynElementManager_43808.htm` 记录 `LMSDynElementManager`、`GetAnalysisEntitiesForSet` 和 `SetAttachmentData`。可按 `Bodies`、`Joints`、`Constraints`、`Forces` 等集合读回模型树。创建或修改元素时用该版本记录的对象和属性。
- `mot-mech/XMLModelFile-QuickStart.htm`、`XMLModelFile-ProductandAnalysis.htm`、`XMLModelFile-MiscellaneousTopics-Automation.htm` 说明带 CAD 引用的 `.LMSMotionDefinition` XML 及脚本导入导出。XML 保存分析实体。接触等引用 CAD 几何的元素需要相应装配已加载。若走 XML 路线，先用 13.6 导出的最小样本核对元素名、实例名、附件和导入方法。具体方法名以同版本对象页和测试环境中实测为准。

## 确认接口确实执行

- 对已开 Motion 的外部 COM 探测曾通过 `CATIA.Application` 返回 `0x800401E3 (MK_E_UNAVAILABLE)`。优先验证 Motion 进程内的原生宏路径。若再次做外部 COM 探测，先确认连接到的宿主确实是 Motion 并可读取其文档与 `LMSDynMotion`。用 ProgID 新建 COM 实例可能启动独立 CATIA。
- 已试用 `catstart.exe` 和安装的 Virtual.Lab 环境启动批处理宏，进程启动或退出码为 0 时也未生成宏标记或 `.CATAnalysis`。重试时先用最小宏写独立标记，确认宏确实执行并能取得 `LMSDynMotion`。之后在副本上依次验证打开装配、创建分析、写入并重新读回至少一个运动副和一个载荷、保存与重开、生成求解输入并试跑。
- Motion 安装附带的 CAA 批处理宏语法说明位于 `<VirtualLab>\CAADoc\Doc\online\CAAScdInfTechArticles\CAAInfInvoking.htm`。批处理宏启动和 Motion 组件初始化需要分别验证。
- 如果本次只能修改或重跑已导出的求解输入，交付时按实际产物说明。单独的求解输入或定义 XML 还需经 Motion 导入或生成原生分析后才能作为可编辑 `.CATAnalysis` 交付。
