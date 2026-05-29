clc; clear;

% 设置参数
m_values = [3, 4];  % 对应的 m 值
nk_pairs = [7, 4; 15, 11];  % (n, k) 对
p_values = [0.1, 0.01];  % 不同的噪声概率
num_trials = 1e6;  % 实验次数，保证统计稳定性

% 记录仿真结果
Pc_simulated = zeros(length(m_values), length(p_values));

% 进行仿真
for i = 1:length(m_values)
    n = nk_pairs(i, 1);
    k = nk_pairs(i, 2);
    
    for j = 1:length(p_values)
        p = p_values(j);
        
        % 生成随机信息比特
        M = randi([0 1], num_trials, k);
        
        % 汉明码编码
        C = encode(M, n, k, 'hamming');
        
        % 生成噪声
        noise = rand(num_trials, n) < p;
        C_noisy = mod(C + noise, 2);  % 添加噪声
        
        % 解码
        Rec = decode(C_noisy, n, k, 'hamming');
        
        % 计算误码率
        bit_errors = sum(sum(M ~= Rec));
        Pc_simulated(i, j) = bit_errors / (num_trials * k);
    end
end

% 输出实验结果
fprintf('汉明码的译码\n');
fprintf('%-10s %-10s %-20s\n', 'm 值', '(n, k)', '译码差错概率 (Pc_仿真)');
for i = 1:length(m_values)
    for j = 1:length(p_values)
        fprintf('%-10d (%2d, %2d)     p=%-6.2f  %-20.5f\n', ...
                m_values(i), nk_pairs(i,1), nk_pairs(i,2), p_values(j), Pc_simulated(i,j));
    end
end
