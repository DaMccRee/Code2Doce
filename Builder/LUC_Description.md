# Library of Unit Control (LUC)

**副标题**: STEP 7 / WinCC Unified (TIA PORTAL V19)  
**文件名**: LUC_SIMATIC  
**SIOS ID**: 109974940  
**支持链接**: [https://support.industry.siemens.com/cs/ww/en/view/109974940](https://support.industry.siemens.com/cs/ww/en/view/109974940)  
**版本**: 0.1  
**作者**: Siemens_FA_SUP

---

## 概述

![LUC Overview](LUC_Overview.png "Library of Unit Controls(LUC) Overview")

Library of Unit Control (LUC) 提供了简化 LPML OMAC 状态单元处理的功能块，符合 ISA-88 标准。

> **注意**  
> LUC 中的所有块均按照编程风格指南创建。  
> 参考：https://support.industry.siemens.com/cs/ww/en/view/81318674

---

## 通用信息

Library of Unit Controls (LUC) 库中的所有块可与以下控制器配合使用：
- SIMATIC S7-1200
- SIMATIC S7-1500(TF) / Software Controller
- S7-PLCSIM 和 PLCSIM Advanced 仿真
- WinCC Unified Panel

这些块作为类型存储在库中，具有以下优势：
- 库项目的中央更新功能
- 库元素的版本控制

> **注意**  
> 有关库处理的一般信息，请参阅库处理指南：  
> https://support.industry.siemens.com/cs/ww/en/view/109747503  
> 以及 S7-1200/1500 编程指南中的"库"章节：  
> https://support.industry.siemens.com/cs/ww/en/view/81318674

### 更多库资源

1. **库主题页面**  
   https://support.industry.siemens.com/cs/ww/en/view/109738702

2. **如何在 STEP 7 (TIA Portal) 中打开库？**  
   https://support.industry.siemens.com/cs/ww/en/view/37364723

3. **TIA Portal 时间节省技巧：全局库**  
   https://support.industry.siemens.com/cs/ww/en/view/78529894

4. **STEP 7 (TIA Portal) 中哪些元素可以作为类型或主副本存储在库中？**  
   https://support.industry.siemens.com/cs/ww/en/view/109476862

5. **如何在启动 TIA Portal V13 及更高版本时自动打开全局库？**  
   https://support.industry.siemens.com/cs/ww/en/view/100451450

6. **用于 STEP 7 (TIA Portal) 和 SIMATIC S7-1200/S7-1500 的 PLC 数据类型库 (LPD)**  
   https://support.industry.siemens.com/cs/ww/en/view/109482396

---

## 补充库

Library of Unit Control (LUC) 扩展了 OMAC LPML 库的功能。因此，使用 LUC 需要将 OMAC LPML 库集成到项目中。

### LPML OMAC PackML 库

OMAC PackML 库 (LPML) 为 SIMATIC 和 SIMOTION 提供了符合 OMAC 标准的模式和状态管理器的用户友好配置和使用基础。

**链接**: https://support.industry.siemens.com/cs/ww/en/view/109821198

---

## 硬件和软件要求

### 硬件
- S7-1200
- S7-1500(TF) / Software Controller
- S7-PLCSIM 和 PLCSIM Advanced 仿真
- WinCC Unified Panel

### 软件
- TIA Portal V19 及以上版本
- STEP 7 Professional
- WinCC Unified

> **注意**  
> 一般来说，可以使用 STEP 7 Basic 打开库，尽管其中包含 STEP 7 Professional 元素（例如 SIMATIC S7-1500 控制器）。在这种情况下，打开库时会收到消息提示。  
> 如果 TIA Portal 中安装的硬件支持，则可以使用所有元素（类型和副本模板）。  
> 如果尝试使用 STEP 7 Basic 从库中复制不受支持的元素（例如 SIMATIC S7-1500 控制器），将显示错误消息。

---

## LUC 概念

![LUC Description](LUC_Description.png "Library of Unit Control(LUC) Description")

Library of Unit Control (LUC) 在单元级别提供有用的功能块，简化了 LPML OMAC 状态模型的控制和监控。

该库根据 ISA 88 结构处理单元的 OMAC 状态模型。

### OMAC 状态模型和 LPMLV2022

生产机器由不同的单元/机器模式（例如手动或生产模式）和状态（例如停止或中止）组成。可以使用命令（例如启动或停止）控制单元状态。LPMLV2022 库提供标准化块，用于根据 OMAC 状态模型控制单元的模式和状态。

![LPMLV2022_UserSenario](LPMLV2022User_scenario.png "LPMLV2022 User scenario")

Library of Unit Control 基于 Library PackML V2022 (LPMLV2022)。它提供标准化块，将 OMAC 状态模型标准与根据 ISA-88 的单元控制和监控同步。

### ISA-88 标准

ISA（国际自动化学会）决定提供一个标准，描述构建批处理过程的方法。它定义了术语和模型，使批处理工厂的设计和操作更容易和统一。该标准名为 ISA-88，是生产机器模块化编程结构的重要基础。

Library of Unit Control 管理 ISA-88 层之间的交互，从单元到设备模块。

![ISA-88](ISA88.png "Library of Unit Control(LUC) ISA 88")

---

## 单元级别

下图说明了如何处理 LPML OMAC 状态单元以及预处理操作员或远程命令（例如通过 OPC UA）的结构。

![LUC Structure](LUC_Structure.png "Library of Unit Control(LUC) Structure")

单元 OMAC 状态模型在 PLC 启动组织块 (OB 100) 中通过配置 DB 进行配置。状态模型通过 HMI 或远程（OPC UA）的 _UnitsGlobalInterface_ DB 进行控制和监控。

命令和 LPML_UnitModeStateManager 之间的处理通过以下块执行：

- **FB LUC_StatusCollector**: 该块接收来自设备模块或任何自定义条件的命令，并考虑单元状态和安全性进行评估。最后，获得 _processCommands_，这些命令将在 _LUC_InterfaceManager_ 块中使用。

- **FB LUC_InterfaceManager**: 操作员可以通过不同的接口（例如通过 HMI、OPC UA 或任何本地自定义条件）更改单元模式和状态。在此块中，收集的命令会考虑从单元和设备模块状态获得的 _processCommands_ 进行评估。评估来自不同接口的命令后，检索相应的命令分配给 _LPMLV2022_UnitModeStateManager_ 块，以执行单元模型状态的模式或状态更改。

### 其他有用的单元级别块

- **FC LUC_StateMachineConfig**: 此块传输 OMAC 模型状态的启用模式、状态、到其他模式的转换、保持和完成命令的用户设置。应在启动组织块 (OB100) 中调用此块。

- **FB LUC_RemoteCtrl_OpcUa**: 此块表示属于 _LUC_InterfaceManager_ 的 OPC UA 方法的调用环境。它调用所有可用方法来控制 _LUC_InterfaceManager_。

- **FB LUC_SignalStack**: 此块表示信号堆栈对象，根据 _LUC_InterfaceManager_ 的当前全局单元状态设置信号堆栈状态。

这些块需要用户设置，因此建议创建一个具有以下结构的 _ConfigurationDB_。有关更多信息，请参阅每个块的描述。

![LUC ConfigurationDB](BlockConfigurationDB.png "Library of Unit Control(LUC) Configuration DB")

---

## 设备模块级别

Library of Unit Control 还管理单元和不同设备模块之间的连接或链接。为此，Library of Unit Control 提供以下块：

- **FC LUC_InterlinkToParent**: 此块用于将设备模块链接或取消链接到单元。如果设备模块已链接，此信息将发送到 _HmiInterface DB_。

从单元的角度来看，如果设备模块已链接，单元会考虑设备模块的反馈。如果未链接，单元将不考虑设备模块的反馈。

### FC LUC_InterlinkToParent 的用例

- 如果单元的某个设备模块正在发送 _StopCommand_，单元将更改为 _Stopping_ 状态。如果设计的机器过程支持此操作，用户可以取消链接设备，并在未链接的模块发送 _cmdStop_ 期间继续生产。

- 如果操作员想要分别对单元的每个设备模块进行维护，用户可以取消链接要进行维护的设备模块。

- 对于设备模块物理上不可用的特定情况，可以从单元取消链接此模块，以便在没有任何不便的情况下继续工作。

---

## 库的结构和设计

以下章节描述了"Library of Unit Control"库的所有块。这些章节的结构与库本身相同。

### 功能和功能块 FCs/FBs

![LUC_BlockStructure](LUC_BlockStructure.png "LUC Block Structure")

#### 主要功能

| 名称 | 版本 |
|------|------|
| LUC_InterfaceManager | V1.2 |
| LUC_StatusCollector | V1.2 |
| LUC_InterlinkToParent | V1.2 |

#### 辅助功能

| 名称 | 版本 |
|------|------|
| LUC_HmiManager | V1.2 |
| LUC_ModeStateToString | V1.2 |
| LUC_SetUnitStatus | V1.2 |

#### 历史记录功能

| 名称 | 版本 |
|------|------|
| LUC_UpdateModeStateHistory | V1.2 |

#### 远程控制和 OPC UA 方法

| 名称 | 版本 |
|------|------|
| LUC_RemoteCtrl_OpcUa | V1.2 |
| LUC_OpcUaMethod_Abort | V1.2 |
| LUC_OpcUaMethod_Clear | V1.2 |
| LUC_OpcUaMethod_Complete | V1.2 |
| LUC_OpcUaMethod_Hold | V1.2 |
| LUC_OpcUaMethod_Reset | V1.2 |
| LUC_OpcUaMethod_SetUnitMode | V1.2 |
| LUC_OpcUaMethod_SetUnitState | V1.2 |
| LUC_OpcUaMethod_Start | V1.2 |
| LUC_OpcUaMethod_StateComplete | V1.2 |
| LUC_OpcUaMethod_Stop | V1.2 |
| LUC_OpcUaMethod_Suspend | V1.2 |
| LUC_OpcUaMethod_Unhold | V1.2 |
| LUC_OpcUaMethod_Unsuspend | V1.2 |

#### 信号堆栈

| 名称 | 版本 |
|------|------|
| LUC_SignalStack | V1.2 |

#### 状态机配置

| 名称 | 版本 |
|------|------|
| LUC_StateMachineConfig | V1.2 |

---

### 用户定义类型 UDTs

![LUC_UDTStructure](LUC_UDTStructure.png "LUC UDT Structure")

#### 主要用户定义类型

| 名称 | 版本 |
|------|------|
| LUC_typeCommands | V1.1 |
| LUC_typeDiagnostics | V1.1 |
| LUC_typeEmFeedback | V1.2 |
| LUC_typeInterlinkMode | V1.2 |
| LUC_typeManagerInterface | V1.2 |
| LUC_typeModeRequests | V1.1 |
| LUC_typeModes | V1.2 |
| LUC_typeMonitoring | V1.2 |
| LUC_typeStateCommands | V1.1 |
| LUC_typeStates | V1.2 |
| LUC_typeUnitModeStateTimes | V1.2 |

#### 辅助功能用户定义类型

| 名称 | 版本 |
|------|------|
| LUC_typeButtons | V1.2 |

#### 历史记录用户定义类型

| 名称 | 版本 |
|------|------|
| LUC_typeModeState | V1.2 |

#### 远程控制用户定义类型

| 名称 | 版本 |
|------|------|
| LUC_typRemoteCtrlConfiguration | V1.1 |

#### 信号堆栈用户定义类型

| 名称 | 版本 |
|------|------|
| LUC_typeSignalStackByBool | V1.1 |
| LUC_typeSignalStackByDInt | V1.2 |
| LUC_typeSignalStackByDWord | V1.2 |
| LUC_typeSignalStackByStatus | V1.2 |
| LUC_typeSignalStackConfiguration | V1.1 |
| LUC_typeSignalStackStateBehaviour | V1.1 |

#### 模式状态管理器用户定义类型

| 名称 | 版本 |
|------|------|
| LUC_typeCompleteCommandConfiguration | V1.2 |
| LUC_typeHoldCommandConfiguration | V1.2 |
| LUC_typeModeConfiguration | V1.2 |
| LUC_typeModeTransitionConfiguration | V1.2 |
| LUC_typeStateConfiguration | V1.2 |
| LUC_typeStateMachineConfiguration | V1.2 |

---

## 操作说明（操作员）

本章概述了用户界面并向您展示如何操作它们。

### 模式请求面板

模式命令允许在单元的不同模式之间切换。

![LUC_ModeCommandFaceplate](LUC_ModeCommandaceplate.png "LUC Mode Faceplate")

#### LUC 模式请求面板接口

![LUC_ModeCommandFaceplate](LUC_ModeCommandFaceplateInterface.png "LUC Mode Command Faceplate")

#### 模式请求接口

| 编号 | 参数 | 功能 |
|------|------|------|
| 1 | toPLC | 通过字类型从 HMI 发送到 PLC 的模式请求 |
| 2 | fromPLC | 从 PLC 发送的模式请求按钮的属性：可见性、允许操作员控制、背景颜色 |
| 3 | ButtonTextList | 使用文本列表自定义按钮文本 |

### 状态命令面板

状态命令为用户提供单元当前状态的概览，并允许用户在不同状态之间切换。要移动到正确的状态，请参阅当前模式的"状态模型"。

![LUC_StateCommandFaceplate](LUC_StateCommandFaceplate.png "LUC State Command Faceplate")

### 链接到父级面板

此库提供一个面板，用于将设备模块链接或取消链接到单元。该面板包含以下功能：

![LUC_InterlinkToParent](LUC_InterlinkToParent.png "LUC Interlink To Parent")

| 编号 | 对象 | 功能 |
|------|------|------|
| 1 | 状态 | 设备模块的状态。绿色：已链接 / 橙色：未链接 |
| 2 | 链接按钮 | 发送链接命令，将设备模块链接到单元。仅在单元处于中止、停止或空闲状态时允许 |
| 3 | 取消链接按钮 | 发送取消链接命令，从单元取消链接设备模块。仅在单元处于中止、停止或空闲状态时允许 |

### 模式状态历史记录

PLC 中存储了先前状态和模式的历史记录。提供了状态机的最后 15 个步骤。FB LUC_UpdateModeStateHistory（在 FB CallUnit 中调用）在每次模式或状态更改时更新该历史记录。此信息发送到 LUC_ModeStateHistory 面板，显示状态机的最后 15 个步骤。

![LUC_ModeStateHistory](LUC_ModeStateHistory.png "LUC Mode State History")

### 信号堆栈

LUC 库为堆栈灯的可视化表示提供了一个动态小部件。堆栈灯显示单元的当前状态。

#### 堆栈灯的工作原理

堆栈灯由 9 个段组成，这些段会根据单元的状态自动均匀分布。

![LUC_SignalStackSVGSample](LUC_SignalStackSVGDSample.png "LUC Signal Stack SVG Sample")

#### 优先级

| 优先级 | 颜色 |
|--------|------|
| 0 | 红色 |
| 1 | 黄色 |
| 2 | 蓝色 |
| 3 | 绿色 |
| 4 | 白色 |
| 5 | 用户定义 |

### 状态模型

状态模型帮助操作员了解单元正在做什么以及需要什么才能进入更高效的状态。状态模型包含一组预定义状态，分为两类：

1. **等待状态**：单元保持在等待状态，直到接收到进入下一状态的命令。等待状态包括空闲、停止、中止等。

2. **操作状态**：单元必须执行一些临时操作并在完成时自动进入下一状态的状态。操作状态以"ing"结尾，包括重置、启动、清除等。

![LUC_StateModelFaceplate](LUC_StateModelFaceplate.png "LUC State Model Faceplate")

---

## LUC 自定义样式

此库中提供了按钮样式。自定义样式文件必须存储在以下位置：[项目文件夹]\UserFiles\Styles。此样式必须用于面板，特别是模式请求和状态命令面板。

---

## 附录

### 服务和支持

#### Industry Online Support

有任何问题或需要帮助吗？

西门子工业在线支持提供 24 小时访问我们的整个服务和支持知识和产品组合。Industry Online Support 是有关我们产品、解决方案和服务信息的中心地址。产品信息、手册、下载、FAQ、应用示例和视频，所有信息只需点击几下鼠标即可访问：

https://support.industry.siemens.com

#### 技术支持

西门子工业技术支持为您提供快速和称职的技术查询支持，提供众多量身定制的服务 - 从基本支持到个人支持合同。请通过 Web 表单向技术支持发送查询：

https://www.siemens.com/industry/supportrequest

#### SITRAIN - 数字工业学院

我们通过实践经验、创新的学习方法和根据客户特定需求定制的概念，为工业提供全球可用的培训课程来支持您。

有关我们提供的培训和课程及其地点和日期的更多信息，请参阅我们的网页：

https://www.siemens.com/sitrain

### 链接和文献

| 编号 | 主题 |
|------|------|
| 1 | Siemens Industry Online Support<br>https://support.industry.siemens.com |
| 2 | 应用示例入口页面链接<br>https://support.industry.siemens.com/cs/ww/en/view/000000000 |
| 3 | SIMATIC S7-1200 和 S7-1500 编程指南和编程风格指南<br>https://support.industry.siemens.com/cs/ww/en/view/81318674 |
| 4 | TIA Portal 中的库处理指南<br>https://support.industry.siemens.com/cs/ww/en/view/109747503 |
| 5 | TIA Portal 中的库<br>https://support.industry.siemens.com/cs/ww/en/view/109738702 |

### 更改文档

| 版本 | 日期 | 修改 |
|------|------|------|
| V1.0.0 | 12/2023 | 首个版本 |
| V1.1.0 | 03/2024 | 行为改进 |
| V1.2.0 | 09/2024 | 行为改进 |

---

## 相关资源

- **西门子工业技术支持中心**: https://support.industry.siemens.com/cs/ww/en/view/109974940
- **LPML OMAC PackML 库**: https://support.industry.siemens.com/cs/ww/en/view/109821198
- **编程风格指南**: https://support.industry.siemens.com/cs/ww/en/view/81318674
- **库处理指南**: https://support.industry.siemens.com/cs/ww/en/view/109747503
