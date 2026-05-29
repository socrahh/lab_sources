clc; clear;

% 定义生成矩阵G和信息矩阵M
G = [1 0 1 1 1; 0 1 1 0 1];
M = [0 0; 0 1; 1 0; 1 1];

% 码字矩阵
C_all = mod(M * G, 2);

% 校验矩阵H
H = [1 0 1 1 0;
     0 1 1 0 1;
     1 1 0 0 0];

% 伴随式-差错图样映射表（下标系数 → 差错图样）
E = [0 0 0 0 0;      % S=[0 0 0], SI=1
     0 0 0 0 1;      % S=[0 0 1], SI=2
     0 0 0 1 0;      % S=[0 1 0], SI=3
     0 0 0 1 1;      % S=[0 1 1], SI=4
     0 0 1 0 0;      % S=[1 0 0], SI=5
     0 1 0 0 0;      % S=[1 0 1], SI=6
     0 0 1 1 0;      % S=[1 1 0], SI=7
     1 0 0 0 0];     % S=[1 1 1], SI=8

% 参数设定
m_values = [10, 1000, 10000];
p_values = [0.2, 0.1, 0.01];

fprintf('%-6d  %-6.2f  %-10.4f  %-10.4f\n', 0, 0, 0, 0); 

for m_idx = 1:length(m_values)
    m = m_values(m_idx);
    for p_idx = 1:length(p_values)
        p = p_values(p_idx);

        % ===== 每次 (m,p) 组合都重新仿真 =====
        err = 0;
        for i = 1:2:m
            % 随机信息位
            msg = randi([0, 1], 1, 2);

            % 编码
            code = mod(msg * G, 2);

            % BSC 信道加噪
            trans = code;
            for j = 1:5
                if rand < p
                    trans(j) = xor(trans(j), 1);   % 比特翻转
                end
            end

            % 接收
            Rec = trans;

            % 计算伴随式
            S = mod(Rec * H', 2);

            % 查表得差错图样
            SI = S(1)*4 + S(2)*2 + S(3) + 1;
            e = E(SI, :);

            % 纠错
            decode = mod(Rec + e, 2);

            % 对比原始信息
            if ~isequal(decode(1:2), msg)   % 取前2位（信息位）
                err = err + 1;
            end
        end

        % 译码误码率
        Pe_simulated = err / (m/2);   % 总共 m/2 组信息

        % 理论值：误组率 ≈ 1 - (1-p)^5 - 5p(1-p)^4
        Pe_theoretical = 1 - (1-p)^5 - 5*p*(1-p)^4;

        fprintf('%-6d  %-6.2f  %-10.4f  %-10.4f\n', ...
                m, p, Pe_simulated, Pe_theoretical);
    end
end
