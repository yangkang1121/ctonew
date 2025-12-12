/**
 * Google Earth Engine Sample Configuration
 * 采样配置文件 - 允许用户自定义采样参数
 */

var Config = {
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
            // 每次采样倍数（用于确保采样足够的点）
            overSampleMultiplier: 2,
            
            // 投影系统
            projection: 'EPSG:4326',
            
            // 空间分辨率
            scales: {
                rice: 30,           // 水稻数据分辨率
                winterwheat_maize: 30, // 冬小麦-玉米数据分辨率
                worldCover: 10      // WorldCover数据分辨率
            },
            
            // 随机种子（用于确保结果可重现）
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
    
    // 数据源配置
    dataSources: {
        // 各类别对应的数据源路径
        rice: 'users/yaka/opti_result_singlerice_result',
        winterwheat_maize: 'users/yaka/opti_result_winterwheat_maize_result',
        worldCover: 'ESA/WorldCover/v100/2020',
        greenhouse: 'users/yaka/dapeng'
    },
    
    // 导出配置
    export: {
        // Google Drive导出设置
        drive: {
            description: 'geospatial_samples_export',
            fileFormat: 'CSV',
            selectors: ['.geo', 'label', 'classID']
        },
        
        // GEE Asset导出设置
        asset: {
            description: 'geospatial_samples_asset',
            assetId: 'users/YOUR_USERNAME/geospatial_samples'  // 请修改为您的用户名
        }
    },
    
    // 地图中心设置（用于可视化）
    map: {
        center: {
            lon: 116.4,
            lat: 39.9,
            zoom: 8
        }
    }
};

// 导出配置以供其他脚本使用
exports.Config = Config;