# EPLAN 数据库 Part 结构分析报告

基于 GitHub 仓库: https://github.com/Suplanus/Suplanus.Eplan.Database

**数据库版本**: EPLAN 2.5  
**技术栈**: Entity Framework (Database First)  
**分析时间**: 2025-10-24

---

## 一、核心表结构总览

### 1.1 主表: `tblPart` (Parts)
**用途**: 存储零部件的基本信息和属性  
**主键**: `id` (INT)  
**业务主键**: `partnr` (零件编号, STRING)  
**唯一标识**: `uniqueid` (STRING)

### 1.2 关键字段分类

#### 基本识别信息 (9 字段)
```csharp
id                  // INT, 主键
partnr              // STRING, 零件编号 (业务主键)
typenr              // STRING, 型号
ordernr             // STRING, 订单号
uniqueid            // STRING, 全局唯一ID
description1        // STRING, 描述1
description2        // STRING, 描述2
description3        // STRING, 描述3
note                // STRING, 备注
```

#### 供应商与制造信息 (3 字段)
```csharp
manufacturer        // STRING, 制造商
supplier            // STRING, 供应商
construction        // STRING, 构造方式
```

#### 尺寸属性 (12 字段)
```csharp
width               // DOUBLE?, 宽度
height              // DOUBLE?, 高度
depth               // DOUBLE?, 深度
weight              // DOUBLE?, 重量
mountingspace       // DOUBLE?, 安装空间
installationdepth   // DOUBLE?, 安装深度
snapheight          // DOUBLE?, 卡扣高度
snapheightmiddleoffset  // DOUBLE?, 卡扣中间偏移
terminaloffsetx     // DOUBLE?, 端子X偏移
terminaloffsety     // DOUBLE?, 端子Y偏移
// 间距字段 (Spacing)
widthspacingleft, widthspacingright
heightspacingabove, heightspacingbelow
depthspacingfront, depthspacingrear
```

#### 工艺类别标志 (12 布尔字段)
```csharp
craftelectro            // 电气
craftmechanic           // 机械
craftfluid              // 流体
crafthydraulic          // 液压
craftpneumatic          // 气动
craftprocess            // 工艺
craftcooling            // 冷却
craftlubrication        // 润滑
craftcoolinglubricant   // 冷却润滑剂
craftgastechnology      // 气体技术
craftfluidundefined     // 未定义流体
```

#### 认证与标准 (5 字段)
```csharp
certificate          // STRING, 证书
certificate_ATEX     // STRING, ATEX认证
certificate_CE       // BOOL, CE认证
certificate_UL       // STRING, UL认证
certificate_VDE      // STRING, VDE认证
```

#### 价格与库存 (9 字段)
```csharp
purchaseprice1       // DECIMAL?, 采购价1
purchaseprice2       // DECIMAL?, 采购价2
salesprice1          // DECIMAL?, 销售价1
salesprice2          // DECIMAL?, 销售价2
packagingprice1      // DECIMAL?, 包装价1
packagingprice2      // DECIMAL?, 包装价2
packagingquantity    // DOUBLE?, 包装数量
discount             // DOUBLE?, 折扣
quantityunit         // STRING, 数量单位
priceunit            // SHORT?, 价格单位
```

#### 分类与组织 (6 字段)
```csharp
class                // SHORT?, 类别
productgroup         // SHORT?, 产品组
productsubgroup      // SHORT?, 产品子组
producttopgroup      // SHORT?, 产品顶层组
functiongroup        // STRING, 功能组
groupnumber          // STRING, 组号
```

#### 图形与宏 (7 字段)
```csharp
graphicmacro         // STRING, 图形宏
groupsymbolmacro     // STRING, 组符号宏
ecabinetmacro        // STRING, eCabinet宏
macro3d              // STRING, 3D宏
picturefile          // STRING, 图片文件
terminal             // STRING, 端子
symbolmacro          // STRING, 符号宏 (在tblVariant中)
```

#### 附件与配件 (4 字段)
```csharp
accessoriesidentifier  // STRING, 附件标识符
isaccessory            // BOOL, 是否为附件
canbelinedup           // BOOL, 可以排列
externalplacement      // BOOL, 外部放置
```

#### 状态与管理 (8 字段)
```csharp
create               // STRING, 创建时间/者
lastchange           // STRING, 最后修改时间/者
discontinued         // BOOL, 已停产
mountinglocation     // INT?, 安装位置
piecetype            // STRING, 部件类型
usage                // STRING, 用途
reportid             // STRING, 报告ID
edpchecksum          // STRING, EDP校验和
```

#### 外部文档 (3 字段)
```csharp
externalDocument1    // STRING, 外部文档1
externalDocument2    // STRING, 外部文档2
externalDocument3    // STRING, 外部文档3
```

#### 维护与寿命 (4 字段)
```csharp
lifetime             // STRING, 寿命
maintenance          // STRING, 维护
wear                 // STRING, 磨损
spare                // STRING, 备件
stress               // STRING, 应力
```

#### 其他标识 (4 字段)
```csharp
identcode            // STRING, 识别代码
identtype            // STRING, 识别类型
codeletter           // STRING, 代码字母
erpnr                // STRING, ERP编号
```

---

## 二、关联表体系 (Position表模式)

EPLAN采用 **"主表 + Position表"** 的架构,通过 `id` 和 `pos` (位置序号) 建立一对多关系:

### 2.1 变体表: `tblVariant`
**关系**: Part 1:N Variant  
**关联字段**: `id` (对应 tblPart.id), `pos` (序号), `variant` (变体名称)  
**用途**: 存储同一零件的不同规格/型号变体

**关键变体属性** (100+ 字段):
```csharp
// 电气属性
voltage, voltageIEC, voltageUL, voltageCSA, voltagetype
electricalcurrent, electricalpower, triggercurrent
currentIEC, currentCSA, currentUL

// 连接属性
connectionmethod, connectiondesignation, connectioncrosssection
contacttype, contactarrangement, pincount

// 尺寸 (变体级别)
panelwidth, panelheight, paneldepth, panelmountingspace
doorwidth, doorheight, doordepth, doormountingspace

// 材料与物理
material, color, design
innerdiameter, outerdiameter, thread
norm, standardinvers

// 线缆与截面
wirecrosssection, wirecrosssectionanddiameter, wirecrosssectionunit
wirecount, crosssectionfrom, crosssectiontill
awgfrom, awgtill

// PLC/自动化
plctype, plcdeviceid, plcobjectdescription, plcstationtype
plciscpu, plcispowersupply, plcisbuscoupler, plcisbusdistributor

// 安全与防护
intrinsicsafety, degofprotection, shortcircuitresistant
pressur level, flow, creepagedistance, airgap

// 其他
symbolfile, symbolnr, firmwareversion, technicalcharacteristics
```

### 2.2 功能模板: `tblFunctionTemplate`
**关系**: Part 1:N FunctionTemplate  
**用途**: 定义零件的功能模板和电气特性

```csharp
id, pos
description, additionaldescription
symbol, symbolmacro
characteristics, connectiondescription
functiondefid, functiondefgroup, functiondefcategory
terminalNr, terminallabeltype, terminalfunction
variant, devicetag, nesteddevicetag
plcbussystem, pipeclass
hasled, hasplugadapter
intrinsicsafety, safetyrelevant
```

### 2.3 端子位置: `tblTerminalPosition`
**关系**: Part 1:N TerminalPosition  
**用途**: 定义端子的三维位置和电气参数

```csharp
id, pos, name, devicetag
xpos, ypos, zpos           // 3D坐标
xdir, ydir, zdir           // 方向向量
direction, type, typeofterminal, terminalfunction
terminalsize, additionallength
maxcrosssection, mincrosssection, maxwirecount
level, targetinfo
twinsleeve
```

### 2.4 机械属性: `tblMechanic`
**关系**: Part 1:1 Mechanic (通过 id 关联)  
**用途**: 存储零件的详细机械属性

```csharp
id  // 直接对应 tblPart.id
// 母线相关
busbarholderpartnr, busbarholdervariant
busbarrailpartnr, busbarrailvariant
barcount, bardistance, bargeometry, barmountingplatedistance

// 门相关
doortype, doorthickness, dooroffsetright, dooroffsettop
doortrabbet, hingeposition

// 面板相关
bottompaneldepth, bottompaneldistance
bottompanelprojectionback, bottompanelprojectionfront, ...
sidepaneldepth, sidepaneldistance, sidepanelprojection...
toppaneldpepth, toppaneldistance, toppanelprojection...
rearpaneldpepth, rearpaneldistance, rearpanelprojection...

// 轨道相关
profiledepth, profileheight, profiledistance
railcrosssection, railmaterial
vprofiledepth, vprofilewidth

// 其他
conductibility, temperaturecoefficient, wallthickness
deliverylength, bundlemindiameter, bundlemaxdiameter
insertpointoffsetx, widthbottom, widthtop
```

### 2.5 装配关系: `tblAssembly`
**关系**: Part 1:N Assembly (父子件关系)  
**用途**: 定义装配关系和BOM结构

```csharp
id           // 父件ID
partnr       // 子件零件号
variant      // 子件变体
parentvariant // 父件变体
pos          // 位置序号
count        // 数量
additionaltext, posnr
C_uniqueid   // 唯一标识
```

### 2.6 模块关系: `tblModule`
**关系**: Part 1:N Module  
**用途**: PLC模块化结构

```csharp
id, partnr, variant
parentvariant, moduleid
pos, count, devicetag
C_uniqueid
```

### 2.7 附件表系列 (4张表)
#### `tblAccessoryPosition` - 附件位置
```csharp
id, partnr, variant, placement
pos, necessary, parttype
C_uniqueid
```

#### `tblAccessoryList` - 附件列表
```csharp
id, name, description
class, create, lastchange
```

#### `tblAccessoryPlacement` - 附件放置
```csharp
id, name, description
class, create, lastchange
```

#### `tblAccessoryPlacementPosition` - 附件放置位置
```csharp
id, pos, name
referencepoint, rotation
xspacing, yspacing, zspacing
movable, C_uniqueid
```

### 2.8 其他Position表
```csharp
tblTerminal                // 端子定义
tblTerminalPosition        // 端子位置
tblDrillingPosition        // 钻孔位置 (angle, xpos, ypos, dimension1-3, type, subtype)
tblBlockingSurfacePosition // 阻挡面位置 (frontside, height, width, xpos, ypos)
tblDoorPosition            // 门位置 (partnr, variant, xpos, ypos, zpos)
tblMountingPanelPosition   // 安装板位置 (partnr, variant, angle, location, xpos, ypos, zpos)
tblSupportBarPosition      // 支撑条位置 (partnr, variant, length, xpos, ypos, zpos)
tblPartConstructionPosition // 零件构造位置 (name, offsetx, offsety)
tblSafetyRelatedValuePosition // 安全相关值位置 (hierarchy1-5, pl, silcl, pfhd, mttfd, lambdad, ...)
```

---

## 三、扩展属性系统

### 3.1 自由属性: `tblFreeProperty`
**关系**: Part 1:N FreeProperty  
**用途**: 用户自定义属性

```csharp
id, pos
description     // 属性描述
val             // 属性值
unit            // 单位
C_uniqueid      // 唯一标识
```

### 3.2 属性: `tblAttribute`
**关系**: Part 1:N Attribute  
**用途**: 标准化属性系统

```csharp
id, pos
class           // 属性类别
val             // 属性值
C_uniqueid
```

---

## 四、辅助表

### 4.1 地址表: `tblAddress`
**用途**: 供应商/制造商联系信息

```csharp
id, class
name1, name2, name3
shortname, longname, title
street, town, state, ziptown, zippobox
pobox, number
phone, fax, email
note, lastchange
```

### 4.2 构造表: `tblConstruction`
**用途**: 构造方式定义

```csharp
id, class
name, designation, variant
create, lastchange
```

### 4.3 配置选项: `tblOption`
**用途**: 系统配置项

```csharp
name     // 选项名
value    // 选项值
```

---

## 五、数据库设计模式总结

### 5.1 主键策略
- **主表 (tblPart)**: `id` (INT, IDENTITY)
- **业务主键**: `partnr` (STRING)
- **全局唯一性**: `uniqueid` (STRING)
- **Position表**: 组合键 `(id, pos)`, 其中 `id` 对应主表, `pos` 为序号

### 5.2 外键关系模式
```sql
-- 一对多关系 (通过 id + pos)
tblPart.id ←→ tblVariant.id (N个Variant)
tblPart.id ←→ tblFunctionTemplate.id (N个FunctionTemplate)
tblPart.id ←→ tblTerminalPosition.id (N个TerminalPosition)

-- 一对一关系 (通过 id)
tblPart.id ←→ tblMechanic.id (1个Mechanic)

-- 父子件关系 (通过 partnr)
tblPart.partnr ←→ tblAssembly.partnr (子件)
```

### 5.3 命名约定
- **表名**: `tbl` + 实体名称 (如 `tblPart`, `tblVariant`)
- **布尔字段**: `is*`, `has*`, `can*` (如 `isaccessory`, `hasled`, `canbelinedup`)
- **位置字段**: `*Position`, `*Offset`, `*Spacing`
- **尺寸字段**: `width`, `height`, `depth` + 方向后缀 (如 `widthspacingleft`)
- **唯一ID**: `C_uniqueid` (所有Position表都有)

### 5.4 字段类型规范
- **ID类型**: `int` (主键)
- **序号**: `short` (pos字段)
- **尺寸/坐标**: `double?` (可空)
- **价格**: `decimal?` (可空)
- **文本**: `string` (无长度限制,在C#模型中)
- **布尔**: `bool` (非空)
- **枚举类**: `short?` (如 class, type)

---

## 六、Entity Framework 配置

### 6.1 DbContext 定义
```csharp
public partial class PartsEntities : DbContext
{
    public PartsEntities() : base("name=PartsEntities") { }
    
    public virtual DbSet<tblPart> Parts { get; set; }
    public virtual DbSet<tblVariant> tblVariants { get; set; }
    public virtual DbSet<tblMechanic> tblMechanics { get; set; }
    public virtual DbSet<tblFunctionTemplate> tblFunctionTemplates { get; set; }
    public virtual DbSet<tblTerminalPosition> tblTerminalPositions { get; set; }
    // ... 更多 DbSet
}
```

### 6.2 使用示例
```csharp
using (PartsEntities partsEntities = new PartsEntities())
{
    foreach (var part in partsEntities.Parts)
    {
        Console.WriteLine(part.partnr);
    }
}
```

---

## 七、实际应用建议

### 7.1 查询Part完整信息的SQL模式
```sql
-- 1. 获取Part基本信息
SELECT * FROM tblPart WHERE partnr = 'XXX';

-- 2. 获取所有变体
SELECT * FROM tblVariant WHERE id = @partId;

-- 3. 获取机械属性
SELECT * FROM tblMechanic WHERE id = @partId;

-- 4. 获取端子信息
SELECT * FROM tblTerminalPosition WHERE id = @partId ORDER BY pos;

-- 5. 获取功能模板
SELECT * FROM tblFunctionTemplate WHERE id = @partId ORDER BY pos;

-- 6. 获取装配关系
SELECT * FROM tblAssembly WHERE id = @partId ORDER BY pos;

-- 7. 获取自由属性
SELECT * FROM tblFreeProperty WHERE id = @partId ORDER BY pos;
```

### 7.2 对你的EDataPortal项目的建议

#### 建议1: 增强树形结构显示
当前你的项目只显示了表名和记录ID,可以优化为:
```python
def get_table_rows(table, pk=None, limit=100):
    # 针对tblPart, 显示 partnr + description1
    if table == 'tblPart':
        sql = "SELECT id, partnr, description1, manufacturer FROM tblPart ORDER BY partnr"
        # 返回: f"{partnr} - {description1}"
    
    # 针对tblVariant, 显示 variant + voltage
    elif table == 'tblVariant':
        sql = "SELECT id, pos, variant, voltage FROM tblVariant WHERE id = ? ORDER BY pos"
        # 返回: f"变体{pos}: {variant} ({voltage})"
```

#### 建议2: 增加关联数据预览
```python
@app.route('/api/detail/<table>/<id>')
def api_detail(table, id):
    # ... 原有代码获取主表数据
    
    # 如果是tblPart, 附加关联数据
    if table == 'tblPart':
        # 获取变体数量
        cursor.execute("SELECT COUNT(*) FROM tblVariant WHERE id = ?", id)
        variant_count = cursor.fetchone()[0]
        result['_variants_count'] = variant_count
        
        # 获取端子数量
        cursor.execute("SELECT COUNT(*) FROM tblTerminalPosition WHERE id = ?", id)
        terminal_count = cursor.fetchone()[0]
        result['_terminals_count'] = terminal_count
    
    return jsonify(result)
```

#### 建议3: 字段名本地化映射
```python
FIELD_NAME_MAP = {
    'partnr': '零件编号',
    'manufacturer': '制造商',
    'ordernr': '订单号',
    'width': '宽度',
    'height': '高度',
    'depth': '深度',
    'voltage': '电压',
    'electricalcurrent': '电流',
    # ... 更多映射
}

def translate_field_name(field_name, lang='zh'):
    if lang == 'zh' and field_name in FIELD_NAME_MAP:
        return FIELD_NAME_MAP[field_name]
    return field_name
```

---

## 八、关键发现与洞察

1. **高度模块化设计**: 通过Position表模式,实现灵活的一对多关系,避免主表字段过度膨胀

2. **工艺多样性**: 通过12个 `craft*` 布尔字段,支持多工艺类型零件 (电气+流体+机械混合)

3. **变体管理**: `tblVariant` 拥有100+字段,是EPLAN最复杂的表,涵盖电气、机械、PLC等所有变体属性

4. **三维空间信息**: 多个Position表包含 `xpos, ypos, zpos` 和方向向量,支持3D布局

5. **国际化支持**: 电气参数分 IEC、UL、CSA 三套标准 (如 `voltageIEC`, `voltageUL`, `voltageCSA`)

6. **BOM管理**: 通过 `tblAssembly` 和 `tblModule` 实现多层级装配关系

7. **扩展性**: `tblFreeProperty` 和 `tblAttribute` 提供用户自定义属性能力

8. **唯一性保证**: 除了数据库主键 `id`, 还有业务主键 `partnr` 和全局 `uniqueid`

---

## 九、参考资源

- **源代码仓库**: https://github.com/Suplanus/Suplanus.Eplan.Database
- **EPLAN版本**: 2.5
- **技术文档**: Entity Framework Database First 模式
- **命名空间**: `Suplanus.Eplan.Database.Parts`

---

**分析完成时间**: 2025-10-24  
**分析工具**: GitHub API + AI代码分析  
**数据完整性**: 基于C# Entity Framework模型逆向工程
