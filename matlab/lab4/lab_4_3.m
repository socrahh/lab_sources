clc,clear
% 定义生成矩阵G和信息矩阵M
G = [1 0 1 1 1; 0 1 1 0 1];
M = [0 0; 0 1; 1 0; 1 1];

% 计算码字矩阵C
C = mod(M * G, 2);

% 手动定义校验矩阵H
H = [1 0 1 1 0;
     0 1 1 0 1;
     1 1 0 0 0];
E = [0 0 0 0 0;
     0 0 0 0 1;
     0 0 0 1 0;
     0 0 0 1 1;
     0 0 1 0 0;
     0 1 0 0 0;
     0 0 1 1 0;
     1 0 0 0 0];


% 定义不同的输入信息位数和信道误码率
m_values = [10, 1000, 10000];
p_values = [0.2, 0.1, 0.01];
fprintf('m         p      Pe仿真      Pe理论\n');
% 遍历不同的m和p，计算Pe仿真值
for m = m_values
    for p = p_values
        [err, L] = simulate_bsc(G, H, E, C, m, p);
        Pe_simulated = err / (m/2);                 % 误组率

        % 理论误组率：不可纠正 = 码字中 ≥2 个信道错误
        Pe_theoretical = 1 - (1-p)^5 - 5*p*(1-p)^4;

        fprintf('%-6d  %-6.2f  %-10.4f  %-10.4f\n', m, p, Pe_simulated, Pe_theoretical);
    end
end
