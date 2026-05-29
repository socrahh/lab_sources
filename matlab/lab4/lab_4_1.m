%hamming 编码
clc;
clear all;
% 定义生成矩阵 G
G = [1 0 0 1 1 0; 0 1 0 1 1 0; 0 0 1 0 1 1];
% 获取生成矩阵的尺寸
[k, n] = size(G);

% 生成所有可能的信息向量
m = (0:2^k-1)';
M = dec2bin(m); % 将十进制数转换为二进制矩阵

% 计算码字矩阵
C = mod(M * G, 2);  %将信息向量 u 与生成矩阵 G 相乘，得到码字 c

% 计算最小距离
s = sum(C, 2); % 计算每个码字的重量
d_min = min(s); % 最小距离是所有非零码字重量的最小值

% 计算码率
R = k / n;

% 将生成矩阵转换为校验矩阵
H = gen2par(G); % 使用 gen2par 函数将生成矩阵转换为校验矩阵

% 显示结果
disp('生成矩阵');
disp(G);
disp('信息向量');
disp(M);
disp('码字矩阵');
disp(C);
disp('最小距离');
disp(d_min);
disp('码率');
disp(R);
disp('校验矩阵');
disp(H);