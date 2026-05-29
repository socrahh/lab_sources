clc;
clear all;

% 定义生成矩阵 G
G = [1 0 0 1 1 0; 0 1 0 1 1 0; 0 0 1 0 1 1];
% 或者根据表 8.11 的要求构造 (7,3) 线性分组码的生成矩阵
% G = [1 0 0 1 1 1 0; 0 1 0 1 1 0 1; 0 0 1 0 1 1 1]; % 示例生成矩阵

% 获取生成矩阵的尺寸
[k, n] = size(G);

% 生成所有可能的信息向量
m = (0:2^k-1)';
M = dec2bin(m); % 将十进制数转换为二进制矩阵

% 计算码字矩阵
C = mod(M * G, 2);

% 计算最小距离
s = sum(C, 2); % 计算每个码字的重量
d_min = min(s); % 最小距离是所有非零码字重量的最小值

% 计算码率
R = k / n;

% 将生成矩阵转换为校验矩阵
H = gen2par(G); % 使用 gen2par 函数将生成矩阵转换为校验矩阵

% 显示结果
disp('generator matrix');
disp(G);

disp('information matrix');
disp(M);

disp('code matrix');
disp(C);

disp('the minimum distance');
disp(d_min);

disp('the code rate');
disp(R);

disp('parity-check matrix');
disp(H);