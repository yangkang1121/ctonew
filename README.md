# Google Earth Engine 样本提取脚本

## 概述

本脚本集从Google Earth Engine中的多个地理空间数据集提取样本点，支持水稻、冬小麦-玉米、森林、建筑、裸地、水体和大棚等7个类别的采样。

## 文件结构

```
/home/engine/project/
├── extract_samples.js   # 完整的独立脚本
├── config.js           # 配置文件
├── utils.js           # 工具函数集合
├── main_sample.js     # 主脚本（推荐使用）
└── README.md          # 使用说明
```

## 数据源

| 类别 | 数据源 | 条件 | 采样目标 |
|------|--------|------|----------|
| 水稻 | opti_result_singlerice_result | eq(1001) | 500点 |
| 冬小麦-玉米 | opti_result_winterwheat_maize_result | eq(2013) | 500点 |
| 森林 | worldCover | eq(10) | 500点 |
| 建筑 | worldCover | eq(50) | 500点 |
| 裸地 | worldCover | eq(60) | 500点 |
| 水体 | worldCover | eq(80) | 500点 |
| 大棚 | users/yaka/dapeng | FeatureCollection | 1000点 |

## 使用方法

### 方法1：使用主脚本（推荐）

1. 将脚本上传到GEE Code Editor
2. 修改config.js中的用户路径：
   ```javascript
   var Config = {
       // 修改为您的用户名
       asset: {
           assetId: 'users/YOUR_USERNAME/geospatial_samples'
       }
   };
   ```
3. 直接运行 `main_sample.js`

### 方法2：使用独立脚本

1. 直接运行 `extract_samples.js`
2. 脚本会自动处理所有类别的采样

### 方法3：自定义采样

```javascript
// 加载工具函数
var Utils = require('users/your_username:utils.js');

// 自定义采样配置
var customCategories = {
    rice: {
        target: 300,  // 自定义采样数量
        path: 'users/yaka/opti_result_singlerice_result',
        value: 1001,
        scale: 30,
        label: 'rice',
        classID: 1001,
        seed: 1
    }
};

// 执行自定义采样
var samples = Utils.quickSample(customCategories);
Utils.exportSamples(samples);
```

## 特性

### 1. 智能采样处理
- 自动处理样本不足情况
- 使用随机采样确保点分布均匀
- 支持不同空间分辨率的数据

### 2. 错误处理
- 每个类别独立处理，避免单个错误影响整体
- 详细错误日志输出
- 边界情况自动处理

### 3. 统计输出
- Console中显示实际采样点数
- 各类别样本分布统计
- 总样本数量汇总

### 4. 多种导出格式
- Google Drive CSV导出
- GEE Assets导出
- 可配置导出参数

## 输出字段

每个样本点包含以下字段：
- `.geo`: 地理坐标信息
- `label`: 类别标签（如'rice', 'forest'）
- `classID`: 类别ID（如10, 50, 1001等）

## 自定义配置

### 修改采样数量

编辑 `config.js`:
```javascript
sampling: {
    targets: {
        rice: 500,           // 修改水稻采样数量
        winterwheat_maize: 500, // 修改小麦玉米采样数量
        // ... 其他类别
    }
}
```

### 修改空间分辨率

```javascript
parameters: {
    scales: {
        rice: 30,           // 水稻数据分辨率
        winterwheat_maize: 30, // 冬小麦-玉米数据分辨率
        worldCover: 10      // WorldCover数据分辨率
    }
}
```

### 修改导出配置

```javascript
export: {
    drive: {
        description: 'my_samples_export',  // 自定义描述
        fileFormat: 'CSV',                 // 或 'SHP', 'GEOJSON'
    },
    asset: {
        assetId: 'users/YOUR_USERNAME/my_samples'  // 自定义资产路径
    }
}
```

## 常见问题

### 1. 数据源访问权限
确保您的GEE账户有访问以下数据源的权限：
- users/yaka/opti_result_singlerice_result
- users/yaka/opti_result_winterwheat_maize_result  
- users/yaka/dapeng
- ESA/WorldCover/v100/2020

### 2. 内存限制
如果遇到内存错误，可以：
- 减少采样数量
- 增加采样时的区域范围限制
- 分批次处理不同类别

### 3. 样本不足
脚本会自动处理样本不足的情况：
- 如果某个类别可用样本少于目标数量
- 将使用所有可用样本而不是报错

## 调试模式

要启用分步调试，修改 `main_sample.js` 中的执行模式：

```javascript
var executionMode = 'stepbystep';  // 改为分步模式
```

## 联系信息

如有问题，请检查：
1. 数据源路径是否正确
2. GEE账户权限是否充足
3. 网络连接是否稳定