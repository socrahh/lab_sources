% 信道容量计算通用代码
clear; clc;

% 输入信道转移概率矩阵
P = [1/3 1/6 1/2; 1/6 1/2 1/3; 1/2 1/3 1/6];

% ========== 参数验证 ==========
% 检查转移矩阵有效性（每行和为1）
if any(abs(sum(P,2) - 1) > 1e-6)
    error('转移矩阵行概率和必须为1');
end

% 获取信道输入和输出的维度
[input_size, output_size] = size(P);

% ========== 判断信道类型 ==========
% 判断是否为对称信道
is_symmetric = 1;
for i = 1:input_size
    if ~isequal(P(i,:), P(1,:))
        is_symmetric = 0;
        break;
    end
end

% 判断是否为准对称信道
is_quasi_symmetric = 1;
for i = 1:input_size
    % 检查每一行是否为置换后的相同行
    if ~any(all(ismember(P(i,:), P(1,:), 'rows')))
        is_quasi_symmetric = 0;
        break;
    end
end

% ========== 设置输入分布 ==========
if is_symmetric
    % 对称信道，输入均匀分布
    p_X = ones(1, input_size) / input_size;
elseif is_quasi_symmetric
    % 准对称信道，需要进一步处理（这里简化为均匀分布）
    p_X = ones(1, input_size) / input_size;
else
    % 非对称信道，需要优化输入分布（这里简化为均匀分布）
    p_X = ones(1, input_size) / input_size;
end

% ========== 计算条件熵H(Y|X) ==========
% 取第一个输入对应的条件概率分布
current_row = P(1,:);
% 计算单行熵值（避免0概率）
non_zero_probs = current_row(current_row > 0);
H_YgivenX = -sum(non_zero_probs .* log2(non_zero_probs));

% ========== 计算输出分布 ==========
% 计算输出概率分布
p_Y = p_X * P;

% ========== 计算输出熵H(Y) ==========
% 避免零概率项使用eps（浮点精度）
non_zero_Y = p_Y(p_Y > 0);
H_Y = -sum(non_zero_Y .* log2(non_zero_Y + eps));

% ========== 计算信道容量 ==========
C = H_Y - H_YgivenX;

% ========== 显示结果 ==========
disp('信道转移矩阵:');
disp(P);
if is_symmetric
    disp('信道类型: 对称信道');
elseif is_quasi_symmetric
    disp('信道类型: 准对称信道');
else
    disp('信道类型: 非对称信道');
end
disp(['条件熵H(Y|X) = ', num2str(H_YgivenX)]);
disp(['输出熵H(Y) = ', num2str(H_Y)]);
disp(['信道容量C = ', num2str(C), ' bits/符号']);