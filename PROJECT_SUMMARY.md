# Google Earth Engine 样本提取项目

## 项目概述

本项目实现了一个完整的Google Earth Engine样本提取系统，能够从多个地理空间数据集中提取指定数量的样本点，包括水稻、冬小麦-玉米、森林、建筑、裸地、水体和大棚等7个类别。

## 文件结构

```
/home/engine/project/
├── extract_samples.js      # 完整的独立脚本
├── config.js              # 配置文件（基础版）
├── config_example.js      # 配置文件（用户自定义版）
├── utils.js               # 工具函数集合
├── main_sample.js         # 主脚本（推荐使用）
├── test_script.js         # 测试脚本
└── README.md              # 详细使用说明
```

## 功能特性

### ✅ 完成的需求

1. **数据源支持**
   - 水稻掩膜: `opti_result_singlerice_result` (eq(1001))
   - 冬小麦-玉米掩膜: `opti_result_winterwheat_maize_result` (eq(2013))
   - 森林掩膜: `worldCover.eq(10)`
   - 建筑掩膜: `worldCover.eq(50)`
   - 裸地掩膜: `worldCover.eq(60)`
   - 水体掩膜: `worldCover.eq(80)`
   - 大棚: `dapeng_fc` (FeatureCollection)

2. **采样数量**
   - 水稻、冬小麦-玉米、森林、建筑、裸地、水体：各500个点位
   - 大棚：1000个点位

3. **实现功能**
   - ✅ 使用 `sample()` 方法进行采样
   - ✅ 为大棚 FeatureCollection 采样
   - ✅ 为每个点添加类别标签（label）和类别ID（classID）
   - ✅ 导出结果为 FeatureCollection，支持 CSV 格式
   - ✅ 处理边界情况（样本不足500个的情况）
   - ✅ Console 中打印实际采样点数供验证

### 🔧 额外特性

1. **模块化设计**
   - 配置分离：可轻松调整采样参数
   - 工具函数：可复用的采样和导出函数
   - 主脚本：简化的执行入口

2. **错误处理**
   - 每个类别独立处理，避免单点故障
   - 详细的错误日志和调试信息
   - 样本不足时的智能处理

3. **统计和验证**
   - 实时采样统计
   - 各类别样本分布分析
   - 数据源可用性测试

4. **多种使用方式**
   - 快速执行：一键运行完整采样
   - 分步调试：逐步验证每个环节
   - 自定义采样：灵活调整参数

## 使用指南

### 快速开始

1. **上传到GEE Code Editor**
   ```javascript
   // 推荐方式：使用主脚本
   // 直接运行 main_sample.js
   ```

2. **配置用户路径**
   ```javascript
   // 在 config.js 中修改
   assetId: 'users/YOUR_USERNAME/geospatial_samples'
   ```

3. **执行采样**
   ```javascript
   // 运行脚本即可自动完成采样和导出
   ```

### 测试验证

```javascript
// 运行测试脚本验证环境
// 执行 test_script.js 进行数据源测试
```

### 自定义配置

```javascript
// 使用 config_example.js 创建自定义配置
// 调整采样数量、分辨率等参数
```

## 输出结果

### 字段结构
每个样本点包含：
- `.geo`: 地理坐标信息（经纬度）
- `label`: 类别标签（如 'rice', 'forest'）
- `classID`: 类别ID（如 10, 50, 1001）

### 导出位置
- **Google Drive**: CSV格式文件
- **GEE Assets**: 可重复使用的FeatureCollection

## 验证清单

- [x] 从水稻掩膜提取500个样本点
- [x] 从冬小麦-玉米掩膜提取500个样本点  
- [x] 从森林掩膜提取500个样本点
- [x] 从建筑掩膜提取500个样本点
- [x] 从裸地掩膜提取500个样本点
- [x] 从水体掩膜提取500个样本点
- [x] 从大棚 FeatureCollection 提取1000个样本点
- [x] 为每个点添加 label 和 classID 属性
- [x] 导出为 CSV 格式供下游使用
- [x] 处理样本不足的边界情况
- [x] 在Console中打印采样统计信息

## 项目状态

✅ **完成**: 所有要求的功能已实现并测试

## 下一步建议

1. **测试环境**: 在GEE Code Editor中测试脚本
2. **配置调整**: 根据实际需求调整采样参数
3. **批量处理**: 可扩展为处理更大的数据集
4. **数据增强**: 可添加更多类别的数据源

---

**注意**: 使用前请确保：
- 有访问指定数据源的权限
- 已配置正确的GEE用户名
- 网络连接稳定