function DE = eeg_de_calculator(eeg_signal)
% EEG微分熵计算函数
% 输入参数：
%   eeg_signal - 脑电信号数据向量
% 输出参数：
%   DE - 微分熵值
%
% 计算公式：DE = 1/2 * ln(2 * pi * e * delta)
% 其中：delta为信号方差，pi为圆周率，e为自然常数

    % 参数验证
    if nargin < 1
        error('请输入脑电信号数据');
    end
    
    if ~isvector(eeg_signal)
        error('输入信号必须为向量');
    end
    
    if length(eeg_signal) < 2
        error('信号长度至少为2');
    end
    
    % 计算信号方差
    delta_squared = var(eeg_signal);
    
    % 检查方差是否为非负值
    if delta_squared < 0
        error('计算得到的方差为负值，数据异常');
    end
    
    % 避免方差为0导致对数计算错误
    if delta_squared == 0
        warning('信号方差为0，微分熵计算结果可能不准确');
        delta_squared = eps; % 使用机器精度最小值
    end
    
    % 计算微分熵
    % DE = 1/2 * ln(2 * pi * e * delta)
    DE = 0.5 * log(2 * pi * exp(1) * delta_squared);
    
%     % 显示计算结果
%     fprintf('脑电信号微分熵计算结果：\n');
%     fprintf('信号长度：%d\n', length(eeg_signal));
%     fprintf('信号方差：%.6f\n', delta_squared);
%     fprintf('微分熵值：%.6f\n', DE);
end