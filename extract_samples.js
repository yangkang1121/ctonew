/**
 * Google Earth Engine Sample Extraction Script
 * 从多个地理空间数据集中提取样本点
 */

// 主要函数：提取样本点
function extractSamples() {
    // 定义采样配置
    var sampleConfig = {
        rice: { target: 500, label: 'rice', classID: 1001 },
        winterwheat_maize: { target: 500, label: 'winterwheat_maize', classID: 2013 },
        forest: { target: 500, label: 'forest', classID: 10 },
        building: { target: 500, label: 'building', classID: 50 },
        bareland: { target: 500, label: 'bareland', classID: 60 },
        water: { target: 500, label: 'water', classID: 80 },
        greenhouse: { target: 1000, label: 'greenhouse', classID: 999 }
    };
    
    var allSamples = ee.FeatureCollection([]);
    
    // 提取各类别样本点
    try {
        // 1. 水稻样本 (opti_result_singlerice_result eq(1001))
        var riceMask = ee.Image('users/yaka/opti_result_singlerice_result').eq(1001);
        var riceSamples = riceMask.selfMask()
            .sample({
                region: riceMask.geometry(),
                numPixels: sampleConfig.rice.target * 2, // 多采样一些以防不足
                seed: 1,
                scale: 30,
                projection: 'EPSG:4326'
            })
            .map(function(feature) {
                return feature.set({
                    'label': sampleConfig.rice.label,
                    'classID': sampleConfig.rice.classID
                });
            });
        
        // 如果样本不足500个，使用所有可用样本
        var actualRiceCount = riceSamples.size();
        riceSamples = ee.conditional(actualRiceCount.lt(sampleConfig.rice.target), 
                                   riceSamples, 
                                   riceSamples.limit(sampleConfig.rice.target));
        
        allSamples = allSamples.merge(riceSamples);
        print('水稻样本点数量:', actualRiceCount.getInfo());
        
    } catch(e) {
        print('水稻数据提取失败:', e);
    }
    
    try {
        // 2. 冬小麦-玉米样本 (opti_result_winterwheat_maize_result eq(2013))
        var wheatMask = ee.Image('users/yaka/opti_result_winterwheat_maize_result').eq(2013);
        var wheatSamples = wheatMask.selfMask()
            .sample({
                region: wheatMask.geometry(),
                numPixels: sampleConfig.winterwheat_maize.target * 2,
                seed: 2,
                scale: 30,
                projection: 'EPSG:4326'
            })
            .map(function(feature) {
                return feature.set({
                    'label': sampleConfig.winterwheat_maize.label,
                    'classID': sampleConfig.winterwheat_maize.classID
                });
            });
        
        var actualWheatCount = wheatSamples.size();
        wheatSamples = ee.conditional(actualWheatCount.lt(sampleConfig.winterwheat_maize.target), 
                                    wheatSamples, 
                                    wheatSamples.limit(sampleConfig.winterwheat_maize.target));
        
        allSamples = allSamples.merge(wheatSamples);
        print('冬小麦-玉米样本点数量:', actualWheatCount.getInfo());
        
    } catch(e) {
        print('冬小麦-玉米数据提取失败:', e);
    }
    
    try {
        // 3. 森林样本 (worldCover.eq(10))
        var worldCover = ee.Image('ESA/WorldCover/v100/2020');
        var forestMask = worldCover.eq(10);
        var forestSamples = forestMask.selfMask()
            .sample({
                region: worldCover.geometry(),
                numPixels: sampleConfig.forest.target * 2,
                seed: 3,
                scale: 10,
                projection: 'EPSG:4326'
            })
            .map(function(feature) {
                return feature.set({
                    'label': sampleConfig.forest.label,
                    'classID': sampleConfig.forest.classID
                });
            });
        
        var actualForestCount = forestSamples.size();
        forestSamples = ee.conditional(actualForestCount.lt(sampleConfig.forest.target), 
                                     forestSamples, 
                                     forestSamples.limit(sampleConfig.forest.target));
        
        allSamples = allSamples.merge(forestSamples);
        print('森林样本点数量:', actualForestCount.getInfo());
        
    } catch(e) {
        print('森林数据提取失败:', e);
    }
    
    try {
        // 4. 建筑样本 (worldCover.eq(50))
        var buildingMask = worldCover.eq(50);
        var buildingSamples = buildingMask.selfMask()
            .sample({
                region: worldCover.geometry(),
                numPixels: sampleConfig.building.target * 2,
                seed: 4,
                scale: 10,
                projection: 'EPSG:4326'
            })
            .map(function(feature) {
                return feature.set({
                    'label': sampleConfig.building.label,
                    'classID': sampleConfig.building.classID
                });
            });
        
        var actualBuildingCount = buildingSamples.size();
        buildingSamples = ee.conditional(actualBuildingCount.lt(sampleConfig.building.target), 
                                       buildingSamples, 
                                       buildingSamples.limit(sampleConfig.building.target));
        
        allSamples = allSamples.merge(buildingSamples);
        print('建筑样本点数量:', actualBuildingCount.getInfo());
        
    } catch(e) {
        print('建筑数据提取失败:', e);
    }
    
    try {
        // 5. 裸地样本 (worldCover.eq(60))
        var barelandMask = worldCover.eq(60);
        var barelandSamples = barelandMask.selfMask()
            .sample({
                region: worldCover.geometry(),
                numPixels: sampleConfig.bareland.target * 2,
                seed: 5,
                scale: 10,
                projection: 'EPSG:4326'
            })
            .map(function(feature) {
                return feature.set({
                    'label': sampleConfig.bareland.label,
                    'classID': sampleConfig.bareland.classID
                });
            });
        
        var actualBarelandCount = barelandSamples.size();
        barelandSamples = ee.conditional(actualBarelandCount.lt(sampleConfig.bareland.target), 
                                       barelandSamples, 
                                       barelandSamples.limit(sampleConfig.bareland.target));
        
        allSamples = allSamples.merge(barelandSamples);
        print('裸地样本点数量:', actualBarelandCount.getInfo());
        
    } catch(e) {
        print('裸地数据提取失败:', e);
    }
    
    try {
        // 6. 水体样本 (worldCover.eq(80))
        var waterMask = worldCover.eq(80);
        var waterSamples = waterMask.selfMask()
            .sample({
                region: worldCover.geometry(),
                numPixels: sampleConfig.water.target * 2,
                seed: 6,
                scale: 10,
                projection: 'EPSG:4326'
            })
            .map(function(feature) {
                return feature.set({
                    'label': sampleConfig.water.label,
                    'classID': sampleConfig.water.classID
                });
            });
        
        var actualWaterCount = waterSamples.size();
        waterSamples = ee.conditional(actualWaterCount.lt(sampleConfig.water.target), 
                                    waterSamples, 
                                    waterSamples.limit(sampleConfig.water.target));
        
        allSamples = allSamples.merge(waterSamples);
        print('水体样本点数量:', actualWaterCount.getInfo());
        
    } catch(e) {
        print('水体数据提取失败:', e);
    }
    
    try {
        // 7. 大棚样本 (users/yaka/dapeng FeatureCollection)
        var dapengFC = ee.FeatureCollection('users/yaka/dapeng');
        var greenhouseSamples = dapengFC
            .randomColumn({
                columnName: 'random',
                seed: 7
            })
            .sort('random')
            .limit(sampleConfig.greenhouse.target)
            .map(function(feature) {
                return feature.set({
                    'label': sampleConfig.greenhouse.label,
                    'classID': sampleConfig.greenhouse.classID
                });
            });
        
        var actualGreenhouseCount = greenhouseSamples.size();
        allSamples = allSamples.merge(greenhouseSamples);
        print('大棚样本点数量:', actualGreenhouseCount.getInfo());
        
    } catch(e) {
        print('大棚数据提取失败:', e);
    }
    
    // 总样本统计
    print('总样本点数量:', allSamples.size().getInfo());
    
    // 按类别统计
    var stats = allSamples.reduceColumns({
        reducer: ee.Reducer.frequencyHistogram().group(),
        groupField: 1
    });
    
    print('各类别样本分布:', stats.getInfo());
    
    return allSamples;
}

// 导出函数
function exportSamples(samples) {
    // 导出到Google Drive
    Export.table.toDrive({
        collection: samples,
        description: 'geospatial_samples_export',
        fileFormat: 'CSV',
        selectors: ['.geo', 'label', 'classID']
    });
    
    // 导出到GEE Assets
    Export.table.toAsset({
        collection: samples,
        description: 'geospatial_samples_asset',
        assetId: 'users/your_username/geospatial_samples'
    });
    
    print('导出任务已提交到Google Drive和GEE Assets');
}

// 可视化函数
function visualizeSamples(samples) {
    // 创建各类别的颜色映射
    var styleParams = {
        color: 'classID',
        pointSize: 5,
        pointShape: 'circle'
    };
    
    Map.addLayer(samples.style(styleParams), {}, '采样点');
    
    // 设置地图中心
    Map.setCenter(116.4, 39.9, 8); // 北京附近作为默认中心
    
    return samples;
}

// 主执行函数
function main() {
    print('开始提取样本点...');
    
    // 提取样本
    var samples = extractSamples();
    
    // 可视化（可选，注释掉以避免地图错误）
    // var visualizedSamples = visualizeSamples(samples);
    
    // 导出样本
    exportSamples(samples);
    
    print('样本提取和导出完成!');
    
    return samples;
}

// 执行主函数
var extractedSamples = main();