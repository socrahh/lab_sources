clear; clc;
format short
% 定义三个实验信道矩阵 [cite: 101, 105]
P1 = [1/3 1/6 1/2; 1/6 1/2 1/3; 1/2 1/3 1/6]; % 对称信道
P2 = [0.5 0.3 0.2; 0.3 0.5 0.2];             % 准对称信道
P3 = [0.6 0.3 0.1; 0.1 0.7 0.2];             % 非对称信道

% 迭代精度（Blahut-Arimoto 终止条件）
e = 0.01;

%汇总信道
P_set   = {P1, P2, P3};
names   = {'强对称信道', '准对称信道', '非对称信道'};

for k = 1:3
    P = P_set{k};
    fprintf('# P%d：%s\n', k);
    fprintf('转移概率矩阵 P =\n');
    disp(P);

    [r, s] = size(P);          % r = 输入数, s = 输出数

    % ==== 转移矩阵合法性校验 ====
    if any(abs(sum(P,2) - 1) > 1e-6)
        error('信道 %d：行概率和不为 1！', k);
    end
%%   方法一：公式法（适用于对称 / 准对称信道）
    % 判断信道类型
    % 检查各行是否均为第一行的置换（即排序后相同）
    row1_sorted = sort(P(1,:)); % 将第一行从小到大排序
    rows_permute = true;
    for i = 2:r
        if ~isequal(sort(P(i,:)), row1_sorted)% 其他行排序后是否相同
            rows_permute = false;
            break;
        end
    end

    % 若行可置换，进一步检查列是否也可置换
    if rows_permute
        col1_sorted = sort(P(:,1));
        cols_permute = true;
        for j = 2:s
            if ~isequal(sort(P(:,j)), col1_sorted)
                cols_permute = false;
                break;
            end
        end
        if cols_permute
            ctype = 1;               % 强对称信道
            cname = '强对称信道';
        else
            ctype = 2;               % 准对称信道
            cname = '准对称信道';
        end
    else
        ctype = 3;                   % 非对称信道（公式法不保证最优）
        cname = '非对称信道';
    end

    fprintf('信道类型：%s\n', cname);

    if ctype == 3
        fprintf('非对称信道，均匀输入不再是最优分布\n');
    end

    % 均匀输入分布（对称/准对称信道的最优分布）
    pX_uniform = ones(1, r) / r;

    % H(Y|X)：任取一行计算条件熵（各行概率集合相同）
    row = P(1,:);
    nonzero_row = row(row > 0);
    H_YgivenX = -sum(nonzero_row .* log2(nonzero_row));

    % H(Y)：由均匀输入计算输出熵
    pY_uniform = pX_uniform * P;            % 输出概率分布
    nonzero_Y = pY_uniform(pY_uniform > 0);
    H_Y = -sum(nonzero_Y .* log2(nonzero_Y));

    C_formula = H_Y - H_YgivenX;            % 信道容量 = I(X;Y)

    fprintf('  输入分布 p(x)     : %s\n', mat2str(pX_uniform, 4));
    fprintf('  输出分布 p(y)     : %s\n', mat2str(pY_uniform, 4));
    fprintf('  条件熵 H(Y|X)     : %.6f bit/符号\n', H_YgivenX);
    fprintf('  输出熵 H(Y)       : %.6f bit/符号\n', H_Y);
    fprintf('  信道容量 C (公式) : %.6f bit/符号\n', C_formula);
end