/**
 * Google Earth Engine Main Sample Script
 * 主样本提取脚本 - 使用配置和工具函数
 */

// 加载工具函数
var Utils = require('users/your_username:utils.js');

// 主要执行函数
function runSampleExtraction() {
    print('=== 开始从多个地理空间数据集中提取样本点 ===');
    
    // 1. 执行快速采样
    print('\n1. 执行批量采样...');
    var samples = Utils.quickSample();
    
    // 2. 导出样本
    print('\n2. 导出样本数据...');
    Utils.exportSamples(samples);
    
    // 3. 可视化样本（可选，注释掉以避免错误）
    print('\n3. 可视化样本点...');
    // Utils.visualizeSamples(samples);
    
    print('\n=== 样本提取完成！ ===');
    print('请检查Google Drive和GEE Assets的任务状态。');
    
    return samples;
}

// 分步骤执行函数（用于调试）
function stepByStepExecution() {
    print('=== 分步执行样本提取 ===');
    
    // 步骤1: 加载数据源
    print('\n步骤1: 验证数据源...');
    var riceImage = ee.Image('users/yaka/opti_result_singlerice_result');
    var wheatImage = ee.Image('users/yaka/opti_result_winterwheat_maize_result');
    var worldCover = ee.Image('ESA/WorldCover/v100/2020');
    var dapengFC = ee.FeatureCollection('users/yaka/dapeng');
    
    print('数据源加载成功');
    
    // 步骤2: 单独采样每个类别
    print('\n步骤2: 分类别采样...');
    
    var samples = ee.FeatureCollection([]);
    
    // 水稻采样
    var riceSamples = Utils.sampleFromRaster(
        'users/yaka/opti_result_singlerice_result', 
        1001, 500, 1, 30, 'rice', 1001
    );
    samples = samples.merge(riceSamples);
    
    // 冬小麦-玉米采样
    var wheatSamples = Utils.sampleFromRaster(
        'users/yaka/opti_result_winterwheat_maize_result', 
        2013, 500, 2, 30, 'winterwheat_maize', 2013
    );
    samples = samples.merge(wheatSamples);
    
    // 森林采样
    var forestSamples = Utils.sampleFromRaster(
        'ESA/WorldCover/v100/2020', 
        10, 500, 3, 10, 'forest', 10
    );
    samples = samples.merge(forestSamples);
    
    // 建筑采样
    var buildingSamples = Utils.sampleFromRaster(
        'ESA/WorldCover/v100/2020', 
        50, 500, 4, 10, 'building', 50
    );
    samples = samples.merge(buildingSamples);
    
    // 裸地采样
    var barelandSamples = Utils.sampleFromRaster(
        'ESA/WorldCover/v100/2020', 
        60, 500, 5, 10, 'bareland', 60
    );
    samples = samples.merge(barelandSamples);
    
    // 水体采样
    var waterSamples = Utils.sampleFromRaster(
        'ESA/WorldCover/v100/2020', 
        80, 500, 6, 10, 'water', 80
    );
    samples = samples.merge(waterSamples);
    
    // 大棚采样
    var greenhouseSamples = Utils.sampleFromFeatureCollection(
        'users/yaka/dapeng', 
        1000, 7, 'greenhouse', 999
    );
    samples = samples.merge(greenhouseSamples);
    
    // 步骤3: 统计结果
    print('\n步骤3: 统计采样结果...');
    var stats = Utils.getSamplingStats(samples);
    
    // 步骤4: 导出结果
    print('\n步骤4: 导出结果...');
    Utils.exportSamples(samples);
    
    print('\n=== 分步执行完成 ===');
    
    return samples;
}

// 验证函数
function validateDataSources() {
    print('=== 验证数据源 ===');
    
    var dataSources = {
        'rice': 'users/yaka/opti_result_singlerice_result',
        'wheat': 'users/yaka/opti_result_winterwheat_maize_result',
        'worldCover': 'ESA/WorldCover/v100/2020',
        'dapeng': 'users/yaka/dapeng'
    };
    
    Object.keys(dataSources).forEach(function(key) {
        try {
            var path = dataSources[key];
            var asset;
            
            if (key === 'dapeng') {
                asset = ee.FeatureCollection(path);
                print(key + ': FeatureCollection 加载成功');
            } else {
                asset = ee.Image(path);
                print(key + ': Image 加载成功');
            }
            
        } catch(e) {
            print(key + ' 数据源加载失败:', e);
        }
    });
    
    print('数据源验证完成');
}

// 主函数选择器
function main() {
    // 验证数据源
    validateDataSources();
    
    // 选择执行模式
    var executionMode = 'quick'; // 'quick' 或 'stepbystep'
    
    var result;
    
    if (executionMode === 'quick') {
        // 快速模式
        result = runSampleExtraction();
    } else {
        // 分步模式（用于调试）
        result = stepByStepExecution();
    }
    
    return result;
}

// 执行主函数
var extractedSamples = main();