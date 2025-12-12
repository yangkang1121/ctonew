/**
 * Google Earth Engine Sample Configuration - 用户自定义版本
 * 
 * 使用说明：
 * 1. 复制此文件并重命名为 config.js
 * 2. 修改下面的配置项为您自己的设置
 * 3. 在其他脚本中引用: require('users/YOUR_USERNAME:config.js').Config
 */

// ============ 用户配置区域 ============

var UserConfig = {
    // 请修改为您的GEE用户名
    username: 'your_username',
    
    // 采样目标配置
    sampling: {
        // 各类别的采样目标
        targets: {
            rice: 500,
            winterwheat_maize: 500,
            forest: 500,
            building: 500,
            bareland: 500,
            water: 500,
            greenhouse: 1000
        },
        
        // 各类别的标签和类别ID映射
        labels: {
            rice: { label: 'rice', classID: 1001 },
            winterwheat_maize: { label: 'winterwheat_maize', classID: 2013 },
            forest: { label: 'forest', classID: 10 },
            building: { label: 'building', classID: 50 },
            bareland: { label: 'bareland', classID: 60 },
            water: { label: 'water', classID: 80 },
            greenhouse: { label: 'greenhouse', classID: 999 }
        },
        
        // 采样参数
        parameters: {
            overSampleMultiplier: 2,  // 超采样倍数
            projection: 'EPSG:4326',  // 投影系统
            
            scales: {
                rice: 30,
                winterwheat_maize: 30,
                worldCover: 10
            },
            
            seeds: {
                rice: 1,
                winterwheat_maize: 2,
                forest: 3,
                building: 4,
                bareland: 5,
                water: 6,
                greenhouse: 7
            }
        }
    },
    
    // 数据源配置（通常不需要修改）
    dataSources: {
        rice: 'users/yaka/opti_result_singlerice_result',
        winterwheat_maize: 'users/yaka/opti_result_winterwheat_maize_result',
        worldCover: 'ESA/WorldCover/v100/2020',
        greenhouse: 'users/yaka/dapeng'
    },
    
    // 导出配置
    export: {
        drive: {
            description: 'geospatial_samples_export',
            fileFormat: 'CSV',
            selectors: ['.geo', 'label', 'classID']
        },
        
        asset: function() {  // 使用函数动态生成用户路径
            return {
                description: 'geospatial_samples_asset',
                assetId: 'users/' + this.username + '/geospatial_samples'
            };
        }
    },
    
    // 地图中心设置
    map: {
        center: {
            lon: 116.4,
            lat: 39.9,
            zoom: 8
        }
    }
};

// ============ 配置验证函数 ============

function validateConfig(config) {
    var errors = [];
    
    if (config.username === 'your_username') {
        errors.push('请在配置中设置您的GEE用户名');
    }
    
    // 验证采样目标
    Object.keys(config.sampling.targets).forEach(function(category) {
        var target = config.sampling.targets[category];
        if (target <= 0) {
            errors.push('类别 ' + category + ' 的采样目标必须大于0');
        }
    });
    
    // 验证标签映射
    Object.keys(config.sampling.labels).forEach(function(category) {
        var labelInfo = config.sampling.labels[category];
        if (!labelInfo.label || !labelInfo.classID) {
            errors.push('类别 ' + category + ' 缺少标签信息');
        }
    });
    
    return {
        valid: errors.length === 0,
        errors: errors
    };
}

// 验证配置
var validation = validateConfig(UserConfig);
if (!validation.valid) {
    print('配置验证失败：');
    validation.errors.forEach(function(error) {
        print('  - ' + error);
    });
} else {
    print('配置验证通过');
}

// ============ 工具函数 ============

// 获取导出的资产配置
function getExportAssetConfig(config) {
    var assetConfig = config.export.asset();
    return {
        description: assetConfig.description,
        assetId: assetConfig.assetId
    };
}

// 动态配置调整函数
function adjustSamplingTargets(config, adjustments) {
    var adjustedConfig = JSON.parse(JSON.stringify(config)); // 深拷贝
    
    Object.keys(adjustments).forEach(function(category) {
        if (adjustedConfig.sampling.targets.hasOwnProperty(category)) {
            adjustedConfig.sampling.targets[category] = adjustments[category];
            print('调整 ' + category + ' 采样目标为: ' + adjustments[category]);
        }
    });
    
    return adjustedConfig;
}

// 示例：快速调整采样数量
function getQuickAdjustments() {
    return {
        // 快速调整示例
        rice: 600,              // 水稻增加到600个
        greenhouse: 800,        // 大棚减少到800个
        // 其他类别保持默认
    };
}

// 导出配置和工具函数
exports = {
    Config: UserConfig,
    validateConfig: validateConfig,
    getExportAssetConfig: getExportAssetConfig,
    adjustSamplingTargets: adjustSamplingTargets,
    getQuickAdjustments: getQuickAdjustments
};