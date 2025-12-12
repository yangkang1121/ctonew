/**
 * Google Earth Engine Sample Utility Functions
 * 实用工具函数集合
 */

// 加载配置
var Config = require('users/your_username:config.js').Config;

// 工具函数：从栅格数据中采样
function sampleFromRaster(imagePath, value, targetCount, seed, scale, label, classID) {
    try {
        print('开始采样 ' + label + '...');
        
        var image = ee.Image(imagePath);
        var mask = image.eq(value);
        
        var samples = mask.selfMask()
            .sample({
                region: mask.geometry(),
                numPixels: targetCount * Config.sampling.parameters.overSampleMultiplier,
                seed: seed,
                scale: scale,
                projection: Config.sampling.parameters.projection
            })
            .map(function(feature) {
                return feature.set({
                    'label': label,
                    'classID': classID
                });
            });
        
        // 检查实际采样数量
        var actualCount = samples.size();
        
        // 如果实际数量少于目标数量，使用所有可用样本
        samples = ee.conditional(actualCount.lt(targetCount), 
                               samples, 
                               samples.limit(targetCount));
        
        print(label + ' 样本点实际数量:', actualCount.getInfo());
        
        return samples;
        
    } catch(e) {
        print('采样 ' + label + ' 失败:', e);
        return ee.FeatureCollection([]);
    }
}

// 工具函数：从FeatureCollection中采样
function sampleFromFeatureCollection(fcPath, targetCount, seed, label, classID) {
    try {
        print('开始采样 ' + label + ' (FeatureCollection)...');
        
        var fc = ee.FeatureCollection(fcPath);
        
        var samples = fc
            .randomColumn({
                columnName: 'random',
                seed: seed
            })
            .sort('random')
            .limit(targetCount)
            .map(function(feature) {
                return feature.set({
                    'label': label,
                    'classID': classID
                });
            });
        
        var actualCount = samples.size();
        print(label + ' 样本点实际数量:', actualCount.getInfo());
        
        return samples;
        
    } catch(e) {
        print('采样 ' + label + ' 失败:', e);
        return ee.FeatureCollection([]);
    }
}

// 采样统计函数
function getSamplingStats(samples) {
    var totalCount = samples.size();
    print('总样本点数量:', totalCount.getInfo());
    
    // 按类别统计
    var groupedStats = samples
        .reduceColumns({
            reducer: ee.Reducer.count().group(),
            groupField: 'label'
        });
    
    var stats = groupedStats.get('groups') || [];
    stats.forEach(function(stat) {
        var label = stat.label;
        var count = stat.count;
        print(label + ' 类别样本数量:', count);
    });
    
    return {
        total: totalCount,
        byCategory: stats
    };
}

// 导出样本函数
function exportSamples(samples, customConfig) {
    var config = customConfig || Config.export;
    
    try {
        // 导出到Google Drive
        Export.table.toDrive({
            collection: samples,
            description: config.drive.description,
            fileFormat: config.drive.fileFormat,
            selectors: config.drive.selectors
        });
        
        // 导出到GEE Assets
        Export.table.toAsset({
            collection: samples,
            description: config.asset.description,
            assetId: config.asset.assetId
        });
        
        print('样本导出任务已提交到Google Drive和GEE Assets');
        
    } catch(e) {
        print('样本导出失败:', e);
    }
}

// 可视化样本函数
function visualizeSamples(samples, mapCenter) {
    var center = mapCenter || Config.map.center;
    
    // 颜色映射
    var colorMap = {
        10: '228B22',    // 森林 - 绿色
        50: 'FF6347',    // 建筑 - 红色
        60: 'D2691E',    // 裸地 - 棕色
        80: '4169E1',    // 水体 - 蓝色
        1001: 'FFD700',  // 水稻 - 金色
        2013: 'ADFF2F',  // 冬小麦-玉米 - 黄绿色
        999: 'FF1493'    // 大棚 - 深粉色
    };
    
    // 创建样式
    var styledSamples = samples.map(function(feature) {
        var classID = feature.get('classID');
        var color = colorMap[classID] || '000000'; // 默认黑色
        
        return feature.set('style:color', color);
    });
    
    Map.addLayer(styledSamples, {
        style: {
            color: 'style:color',
            pointSize: 6,
            pointShape: 'circle'
        }
    }, '采样点');
    
    Map.setCenter(center.lon, center.lat, center.zoom);
    
    return styledSamples;
}

// 快速采样主函数
function quickSample(categories, customConfig) {
    var config = customConfig || Config;
    var allSamples = ee.FeatureCollection([]);
    
    // 默认类别配置
    var defaultCategories = {
        rice: {
            target: config.sampling.targets.rice,
            path: config.dataSources.rice,
            value: 1001,
            scale: config.sampling.parameters.scales.rice,
            label: config.sampling.labels.rice.label,
            classID: config.sampling.labels.rice.classID,
            seed: config.sampling.parameters.seeds.rice
        },
        winterwheat_maize: {
            target: config.sampling.targets.winterwheat_maize,
            path: config.dataSources.winterwheat_maize,
            value: 2013,
            scale: config.sampling.parameters.scales.winterwheat_maize,
            label: config.sampling.labels.winterwheat_maize.label,
            classID: config.sampling.labels.winterwheat_maize.classID,
            seed: config.sampling.parameters.seeds.winterwheat_maize
        },
        forest: {
            target: config.sampling.targets.forest,
            path: config.dataSources.worldCover,
            value: 10,
            scale: config.sampling.parameters.scales.worldCover,
            label: config.sampling.labels.forest.label,
            classID: config.sampling.labels.forest.classID,
            seed: config.sampling.parameters.seeds.forest
        },
        building: {
            target: config.sampling.targets.building,
            path: config.dataSources.worldCover,
            value: 50,
            scale: config.sampling.parameters.scales.worldCover,
            label: config.sampling.labels.building.label,
            classID: config.sampling.labels.building.classID,
            seed: config.sampling.parameters.seeds.building
        },
        bareland: {
            target: config.sampling.targets.bareland,
            path: config.dataSources.worldCover,
            value: 60,
            scale: config.sampling.parameters.scales.worldCover,
            label: config.sampling.labels.bareland.label,
            classID: config.sampling.labels.bareland.classID,
            seed: config.sampling.parameters.seeds.bareland
        },
        water: {
            target: config.sampling.targets.water,
            path: config.dataSources.worldCover,
            value: 80,
            scale: config.sampling.parameters.scales.worldCover,
            label: config.sampling.labels.water.label,
            classID: config.sampling.labels.water.classID,
            seed: config.sampling.parameters.seeds.water
        },
        greenhouse: {
            target: config.sampling.targets.greenhouse,
            path: config.dataSources.greenhouse,
            scale: null, // FeatureCollection不需要scale
            label: config.sampling.labels.greenhouse.label,
            classID: config.sampling.labels.greenhouse.classID,
            seed: config.sampling.parameters.seeds.greenhouse
        }
    };
    
    // 使用传入的categories或默认配置
    var categoriesToProcess = categories || defaultCategories;
    
    // 批量采样
    Object.keys(categoriesToProcess).forEach(function(category) {
        var cat = categoriesToProcess[category];
        
        var samples;
        if (category === 'greenhouse') {
            // FeatureCollection采样
            samples = sampleFromFeatureCollection(
                cat.path, cat.target, cat.seed, cat.label, cat.classID
            );
        } else {
            // 栅格数据采样
            samples = sampleFromRaster(
                cat.path, cat.value, cat.target, cat.seed, 
                cat.scale, cat.label, cat.classID
            );
        }
        
        allSamples = allSamples.merge(samples);
    });
    
    // 获取统计信息
    var stats = getSamplingStats(allSamples);
    
    return allSamples;
}

// 示例用法函数
function runExample() {
    print('开始快速采样示例...');
    
    // 执行快速采样
    var samples = quickSample();
    
    // 导出样本
    exportSamples(samples);
    
    // 可视化（可选，注释掉以避免地图错误）
    // visualizeSamples(samples);
    
    print('采样示例完成！');
    
    return samples;
}

// 导出工具函数
exports = {
    sampleFromRaster: sampleFromRaster,
    sampleFromFeatureCollection: sampleFromFeatureCollection,
    getSamplingStats: getSamplingStats,
    exportSamples: exportSamples,
    visualizeSamples: visualizeSamples,
    quickSample: quickSample,
    runExample: runExample
};