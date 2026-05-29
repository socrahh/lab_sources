function [codes, avg_len, entropy, efficiency] = Info_3(prob)
% 流程图说明
% 建表阶段
%     开始 → 概率检测 → 对输入概率降序排列
%     → 建立空码表 n×(n-1) → 排序后概率作为码表第一列
%     → 合并每列最后两个元素作为新列（每列递减的元素在最后补零）
%     → 是否最后一列？是 → 输出合并后的序列表
%
%回溯编码阶段
%     从列表倒数第二列开始 → 去除前一列特征元素
%     → 与本列元素比较，相等元素记下标号
%     → 建立空码表 n×(n-1)
%     → i>1 & 本列是否有元素相等？是→标号+1，否→标号为1
%     → 对标号元素编码，对合并元素编码
%     → 是否最后一列？是 → 输出编码码字 → 结束
%
% 输入：
%   prob  - 信源概率分布（行或列向量，和应等于1）
%
% 输出：
%   codes      - 哈夫曼码字（cell数组，对应降序排列后的符号）
%   avg_len    - 平均码长（bit/符号）
%   entropy    - 信源熵（bit/符号）
%   efficiency - 编码效率（%）
%
% 使用示例：
%   prob = [0.2, 0.19, 0.18, 0.17, 0.15, 0.1, 0.01];
%   [codes, avg_len, entropy, efficiency] = huffman_encode(prob);

%% 概率检测
prob = prob(:)';   % 统一为行向量
if abs(sum(prob) - 1) > 1e-6
    error('概率之和 = %.6f ≠ 1，请检查输入！', sum(prob));
end
if any(prob < 0)
    error('存在负概率，请检查输入！');
end
n = length(prob);

%%对输入概率降序排列
[p, ~] = sort(prob, 'descend');

%建立序列表
% seq_list{k} 存第 k 列的有效概率向量（已降序）
%   第1列：n个元素
%   第2列：n-1个元素
%   …
%   第n-1列：2个元素
%
% merge_pos(k) 记录：第k列中，"合并元素"所在的行号（用于回溯时定位）

seq_list   = cell(n-1, 1);
merge_pos  = zeros(n-1, 1);
seq_list{1} = p;

for k = 1 : n-2
    cur = seq_list{k};
    m   = length(cur);
    
    % 合并末尾两个（最小的两个）
    merged_val = cur(m-1) + cur(m);
    
    % 新列 = 前 m-2 个元素 + 合并值，降序排列
    new_col = sort([cur(1:m-2); merged_val], 'descend');
    seq_list{k+1} = new_col;
    
    % 合并元素在新列中的位置（取第一个匹配位置）
    merge_pos(k+1) = find(abs(new_col - merged_val) < 1e-9, 1, 'first');
end

% 打印序列表
fprintf('=== 建表阶段：序列表 ===\n');
for k = 1:n-1
    fprintf('  第%2d列 (%d个元素): ', k, length(seq_list{k}));
    fprintf('%.4f  ', seq_list{k});
    fprintf('\n');
end

%回溯编码阶段
% code_map{k} 是 cell 数组，存储第 k 列每个元素对应的码字（字符串）
% 从第 n-1 列（只有2个元素）赋初始码字，然后向左回溯到第 1 列

code_map = cell(n-1, 1);

% 初始化第 n-1 列（只有2个元素，根节点的两个子节点）
% 概率较大（降序第1位）→ '0'，概率较小（降序第2位）→ '1'
code_map{n-1} = {'0'; '1'};

% 从第 n-2 列向左回溯到第 1 列
for k = n-2 : -1 : 1
    cur      = seq_list{k};      % 第k列（m个元素）
    nxt      = seq_list{k+1};    % 第k+1列（m-1个元素）
    nxt_code = code_map{k+1};    % 第k+1列的码字
    m        = length(cur);
    m_nxt    = length(nxt);
    
    % --- 找合并元素在第k+1列中的位置及其码字 ---
    mp           = merge_pos(k+1);   % 合并元素在第k+1列中的行号
    merged_code  = nxt_code{mp};     % 合并元素已有的码字前缀
    
    % --- 特征元素：第k+1列去掉第mp行 ---
    feat_rows = setdiff(1:m_nxt, mp);
    feat_vals = nxt(feat_rows);
    feat_code = nxt_code(feat_rows);
    
    % --- 建立第k列的码字表 ---
    new_code = cell(m, 1);
    
    % 对第k列前 m-2 个元素（非合并），与特征元素匹配赋码
    % 流程图：与本列元素比较相等的记下标号
    %          i>1 & 本列是否元素相等？是→标号+1，否→标号为1
    feat_count = containers.Map('KeyType','double','ValueType','double');
    for i = 1:m-2
        v = cur(i);
        if isKey(feat_count, v)
            feat_count(v) = feat_count(v) + 1;
        else
            feat_count(v) = 1;
        end
        label = feat_count(v);  % 当前是值v中第label次出现
        
        % 在特征元素中找第label个等于v的
        idx_in_feat = find(abs(feat_vals - v) < 1e-9);
        pick = min(label, length(idx_in_feat));
        new_code{i} = feat_code{idx_in_feat(pick)};
    end
    
    % 对末尾两个元素（即被合并的两个）赋码
    % 在合并元素的码字基础上追加 '0' 和 '1'
    new_code{m-1} = [merged_code, '0'];  % 概率较大的子节点编0
    new_code{m}   = [merged_code, '1'];  % 概率较小的子节点编1
    
    code_map{k} = new_code;
end

% 第1列的码字即为最终哈夫曼码字
codes = code_map{1};

%% 计算
code_lengths = cellfun(@length, codes);
avg_len      = sum(p .* code_lengths');
p_nz         = p(p > 0);
entropy      = -sum(p_nz .* log2(p_nz));
efficiency   = entropy / avg_len * 100;

%% 输出结果
fprintf('\n=== 哈夫曼编码结果 ===\n');
fprintf('%-10s %-16s %-8s\n', '概率', '哈夫曼码字', '码字长度');
fprintf('%s\n', repmat('-', 1, 38));
for i = 1:n
    fprintf('%-10.4f %-16s %-8d\n', p(i), codes{i}, code_lengths(i));
end
fprintf('\n平均码长    L   = %.4f bit/符号\n', avg_len);
fprintf('信源熵      H   = %.4f bit/符号\n', entropy);
fprintf('编码效率    eta = %.2f%%\n', efficiency);
end