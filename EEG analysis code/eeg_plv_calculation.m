
function [plv_results, band_stats] = eeg_plv_calculation(eeg_data, band_names, save_results, sessions, sub)
% EEG多波段PLV连接分析（trial×64×时间点×波段版本）
% 输入参数：
%   eeg_data: 多维阵列 [trial数 × 64通道 × 时间点 × 波段数]
%   band_names: 波段名称，如{'delta','theta','alpha','beta','gamma'}
%   save_results: 是否保存结果，默认为true
% 输出：
%   plv_results: 结构体，包含各波段的64×64 PLV矩阵
%   band_stats: 各波段的统计信息

% 参数检查与默认值设置
if nargin < 3
    save_results = true;
end

if nargin < 2
    band_names = {'delta', 'theta', 'alpha', 'beta', 'gamma'};
%     band_names = {'lowbeta', 'highbeta'};

end

% 获取数据维度
[num_trials, num_channels, num_points, num_bands] = size(eeg_data);

% 验证输入
if num_bands ~= length(band_names)
    warning('波段数量与波段名称数量不匹配，使用默认索引命名');
    band_names = arrayfun(@(x) sprintf('band_%d', x), 1:num_bands, 'UniformOutput', false);
end

if num_channels ~= 64
    warning('通道数不是64，当前为%d', num_channels);
end

% 初始化结果存储
plv_results = struct();
band_stats = struct();

fprintf('开始计算EEG各波段PLV连接矩阵...\n');
fprintf('数据维度: %d×%d×%d×%d\n', num_trials, num_channels, num_points, num_bands);

% 遍历每个波段
for band_idx = 1:num_bands
    current_band = band_names{band_idx};
    fprintf('\n正在处理 %s 波段 (%d/%d)...\n', current_band, band_idx, num_bands);
    
    % 计算当前波段的PLV矩阵
    plv_matrix = compute_plv_for_band(eeg_data, band_idx, sub);
    
    % 存储结果
    plv_results.(current_band) = plv_matrix;
    
    % 计算统计信息
    non_diag_values = plv_matrix(~eye(size(plv_matrix)));
    band_stats.(current_band) = struct(...
        'min', min(non_diag_values), ...
        'max', max(non_diag_values), ...
        'mean', mean(non_diag_values), ...
        'std', std(non_diag_values), ...
        'median', median(non_diag_values) ...
    );
    
    % 显示统计信息
    stats = band_stats.(current_band);
    fprintf('  PLV统计: 最小值=%.4f, 最大值=%.4f, 平均值=%.4f\n', ...
        stats.min, stats.max, stats.mean);
    
    % 保存单个波段结果
    if save_results
        filename = sprintf(['A_s' num2str(sessions) '_plv_matrix_%s_' sprintf('%02d', sub) '.mat'], current_band);
        save(filename, 'plv_matrix');
        fprintf('  %s 波段PLV矩阵已保存: %s\n', current_band, filename);

    end
    
%     % 可视化结果
%     if save_results
%         visualize_plv_matrix(plv_matrix, current_band, band_idx,sessions);
%     end
end

% 保存汇总结果
if save_results
    save(['A_s' num2str(sessions) '_eeg_plv_results_summary' sprintf('%02d', sub) '.mat'], 'plv_results', 'band_stats', 'band_names');
    fprintf('\n所有波段PLV结果已汇总保存到 eeg_plv_results_summary.mat\n');
end

fprintf('\nPLV连接分析完成！共处理了 %d 个波段。\n', num_bands);

end

function plv_matrix = compute_plv_for_band(eeg_data, band_idx, sub)
% 计算单个波段的PLV连接矩阵

[~, num_channels, num_points] = size(eeg_data(:, :, :, band_idx));

% 初始化PLV矩阵
plv_matrix = zeros(num_channels, num_channels);

% 预计算所有通道的相位
phases_all = zeros(num_channels, num_points);

fprintf('  计算瞬时相位...\n');
% for tr = 1:num_trials
    for ch = 1:num_channels
        signal = squeeze(eeg_data(sub, ch, :, band_idx));
        analytic_signal = hilbert(signal);
        phases_all(ch, :) = angle(analytic_signal);
    end
% end

fprintf('  计算通道间PLV...\n');
% 计算所有通道对的PLV


for ch1 = 1:num_channels
    if mod(ch1, 10) == 0
        fprintf('    已完成 %d/%d 通道\n', ch1, num_channels);
    end
    
    for ch2 = ch1:num_channels
        if ch1 == ch2
            plv_matrix(ch1, ch2) = 1; % 自连接
        else
%             plv_sum = 0;
            % 遍历所有trial计算平均PLV
%             for tr = 1:num_trials
                phase1 = squeeze(phases_all(ch1, :));
                phase2 = squeeze(phases_all(ch2, :));
                
                % 计算相位差并求PLV
                phase_diff = phase1 - phase2;
                complex_phase = exp(1i * phase_diff);
                plv_trial = abs(mean(complex_phase));
%                 plv_sum = plv_sum + plv_trial;
%             end
            
            % 计算跨trial的平均PLV
%             plv_value = plv_sum / num_trials;
            plv_value = plv_trial; % 不求sub平均

            % 填充对称矩阵
            plv_matrix(ch1, ch2) = plv_value;
            plv_matrix(ch2, ch1) = plv_value;
%             end
        end
    end
end
% end

end

function visualize_plv_matrix(plv_matrix, band_name, band_idx,sessions)
% 可视化PLV矩阵

figure('Position', [100 + (band_idx-1)*50, 100 + (band_idx-1)*50, 1200, 500]);

% 主连接矩阵图
subplot(1,2,1);
imagesc(plv_matrix);
colorbar;
caxis([0 1]);
title(sprintf(['s' num2str(sessions) '%s波段PLV连接矩阵'], band_name), 'FontSize', 14, 'FontWeight', 'bold');
xlabel('通道编号');
ylabel('通道编号');
axis square;
colormap(jet);

% 统计信息显示
subplot(1,2,2);
non_diag = plv_matrix(~eye(size(plv_matrix)));
histogram(non_diag, 30, 'FaceColor', '#0072BD', 'EdgeColor', 'none');
title(['s' num2str(sessions) 'PLV值分布直方图'], 'FontSize', 12);
xlabel('PLV值');
ylabel('频数');
grid on;

% 添加统计信息文本
stats_str = sprintf(['统计信息:\\n'...
                    '通道数: %d\\n'...
                    'trial数: %d\\n'...
                    '最小值: %.4f\\n'...
                    '最大值: %.4f\\n'...
                    '平均值: %.4f\\n'...
                    '标准差: %.4f\\n'...
                    '中位数: %.4f'], ...
                    size(plv_matrix, 1), size(plv_matrix, 1), ...
                    min(non_diag), max(non_diag), ...
                    mean(non_diag), std(non_diag), median(non_diag));
stats_str = {
    '统计信息:'
    sprintf('通道数: %d', size(plv_matrix,1))
    sprintf('trial数: %d', size(plv_matrix,1))
    sprintf('最小值: %.4f', min(non_diag))
    sprintf('最大值: %.4f', max(non_diag))
    sprintf('平均值: %.4f', mean(non_diag))
    sprintf('标准差: %.4f', std(non_diag))
    sprintf('中位数: %.4f', median(non_diag))
    };
text(0.05, 0.95, stats_str, 'Units', 'normalized', 'FontSize', 11, ...
    'VerticalAlignment', 'top', 'HorizontalAlignment', 'left', ...
    'BackgroundColor', 'white', 'EdgeColor', 'black');

% 保存图像
if exist('plv_figures', 'dir') ~= 7
    mkdir('plv_figures');
end
% current_session=num2str(sessions);
saveas(gcf, sprintf('plv_figures/s%d_plv_matrix_%s.png',sessions, band_name));
saveas(gcf, sprintf('plv_figures/s%d_plv_matrix_%s.fig',sessions, band_name));

end
