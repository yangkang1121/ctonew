/**
 * Google Earth Engine Test Script
 * 测试脚本 - 验证数据源和小规模采样测试
 */

// 验证数据源函数
function testDataSources() {
    print('=== 开始测试数据源 ===');
    
    var dataSources = {
        rice: 'users/yaka/opti_result_singlerice_result',
        winterwheat_maize: 'users/yaka/opti_result_winterwheat_maize_result',
        worldCover: 'ESA/WorldCover/v100/2020',
        dapeng: 'users/yaka/dapeng'
    };
    
    var results = {};
    
    Object.keys(dataSources).forEach(function(name) {
        try {
            print('测试数据源: ' + name);
            var path = dataSources[name];
            var asset;
            
            if (name === 'dapeng') {
                asset = ee.FeatureCollection(path);
                var count = asset.size();
                print('  ' + name + ': FeatureCollection 加载成功, 特征数量: ' + count.getInfo());
                results[name] = { success: true, type: 'FeatureCollection', count: count.getInfo() };
            } else {
                asset = ee.Image(path);
                var footprint = asset.geometry();
                print('  ' + name + ': Image 加载成功');
                results[name] = { success: true, type: 'Image', footprint: footprint.bounds().getInfo() };
            }
            
        } catch(e) {
            print('  ' + name + ' 数据源加载失败: ' + e);
            results[name] = { success: false, error: e };
        }
    });
    
    print('=== 数据源测试完成 ===');
    return results;
}

// 测试小规模采样
function testSmallSampling() {
    print('=== 开始小规模采样测试 ===');
    
    var testSamples = ee.FeatureCollection([]);
    var testConfig = {
        rice: { target: 10, value: 1001, scale: 30 },
        forest: { target: 10, value: 10, scale: 10 },
        greenhouse: { target: 5, seed: 999 }
    };
    
    // 测试水稻采样
    try {
        print('测试水稻小规模采样...');
        var riceImage = ee.Image('users/yaka/opti_result_singlerice_result');
        var riceMask = riceImage.eq(1001);
        var riceSamples = riceMask.selfMask()
            .sample({
                region: riceMask.geometry(),
                numPixels: 20,
                seed: 1,
                scale: 30
            })
            .map(function(feature) {
                return feature.set({
                    'label': 'rice_test',
                    'classID': 1001
                });
            })
            .limit(10);
        
        var riceCount = riceSamples.size();
        print('  水稻测试样本数量: ' + riceCount.getInfo());
        testSamples = testSamples.merge(riceSamples);
        
    } catch(e) {
        print('  水稻测试失败: ' + e);
    }
    
    // 测试森林采样
    try {
        print('测试森林小规模采样...');
        var worldCover = ee.Image('ESA/WorldCover/v100/2020');
        var forestMask = worldCover.eq(10);
        var forestSamples = forestMask.selfMask()
            .sample({
                region: worldCover.geometry(),
                numPixels: 20,
                seed: 2,
                scale: 10
            })
            .map(function(feature) {
                return feature.set({
                    'label': 'forest_test',
                    'classID': 10
                });
            })
            .limit(10);
        
        var forestCount = forestSamples.size();
        print('  森林测试样本数量: ' + forestCount.getInfo());
        testSamples = testSamples.merge(forestSamples);
        
    } catch(e) {
        print('  森林测试失败: ' + e);
    }
    
    // 测试大棚采样
    try {
        print('测试大棚小规模采样...');
        var dapengFC = ee.FeatureCollection('users/yaka/dapeng');
        var greenhouseSamples = dapengFC
            .randomColumn({ columnName: 'random', seed: 3 })
            .sort('random')
            .limit(5)
            .map(function(feature) {
                return feature.set({
                    'label': 'greenhouse_test',
                    'classID': 999
                });
            });
        
        var greenhouseCount = greenhouseSamples.size();
        print('  大棚测试样本数量: ' + greenhouseCount.getInfo());
        testSamples = testSamples.merge(greenhouseSamples);
        
    } catch(e) {
        print('  大棚测试失败: ' + e);
    }
    
    // 输出测试结果统计
    var totalTestCount = testSamples.size();
    print('总测试样本数量: ' + totalTestCount.getInfo());
    
    // 可视化测试样本（可选）
    try {
        Map.addLayer(testSamples, {
            color: 'classID',
            pointSize: 8,
            pointShape: 'circle'
        }, '测试样本点');
        Map.setCenter(116.4, 39.9, 10);
    } catch(e) {
        print('可视化失败: ' + e);
    }
    
    print('=== 小规模采样测试完成 ===');
    return testSamples;
}

// 测试导出功能（模拟）
function testExportFunctionality(samples) {
    print('=== 测试导出功能 ===');
    
    try {
        // 测试统计
        var stats = samples.reduceColumns({
            reducer: ee.Reducer.count().group(),
            groupField: 'label'
        });
        
        print('样本统计:');
        var groups = stats.get('groups') || [];
        groups.forEach(function(group) {
            print('  ' + group.label + ': ' + group.count);
        });
        
        // 测试筛选器
        var riceSamples = samples.filter(ee.Filter.eq('label', 'rice_test'));
        print('水稻测试样本数量: ' + riceSamples.size().getInfo());
        
        print('导出功能测试通过');
        
    } catch(e) {
        print('导出功能测试失败: ' + e);
    }
    
    print('=== 导出功能测试完成 ===');
}

// 完整的测试流程
function runFullTest() {
    print('🚀 开始完整的GEE采样脚本测试');
    print('==========================================');
    
    // 1. 测试数据源
    print('\n步骤1: 测试数据源');
    var sourceResults = testDataSources();
    
    // 2. 小规模采样测试
    print('\n步骤2: 小规模采样测试');
    var testSamples = testSmallSampling();
    
    // 3. 导出功能测试
    print('\n步骤3: 导出功能测试');
    testExportFunctionality(testSamples);
    
    // 4. 总结测试结果
    print('\n步骤4: 测试结果总结');
    var allSourcesWorking = Object.values(sourceResults).every(function(result) {
        return result.success;
    });
    
    if (allSourcesWorking) {
        print('✅ 所有数据源测试通过，可以运行完整采样脚本');
    } else {
        print('❌ 部分数据源测试失败，请检查数据源配置');
    }
    
    var sampleCount = testSamples.size().getInfo();
    if (sampleCount > 0) {
        print('✅ 采样功能正常，获得 ' + sampleCount + ' 个测试样本');
    } else {
        print('❌ 采样功能异常，没有获得测试样本');
    }
    
    print('\n==========================================');
    print('🏁 测试完成！如果所有测试通过，可以运行完整的采样脚本。');
    
    return {
        dataSources: sourceResults,
        testSamples: testSamples,
        ready: allSourcesWorking && sampleCount > 0
    };
}

// 执行完整测试
var testResults = runFullTest();