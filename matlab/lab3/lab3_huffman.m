% 实验三：霍夫曼编码实现

clc; clear;

prob_sets = {
    [0.20, 0.19, 0.18, 0.17, 0.15, 0.10, 0.01],
    [0.40, 0.20, 0.20, 0.10, 0.10]
};

for s = 1:length(prob_sets)
    prob = prob_sets{s};
    fprintf('\nP%d\n', s);

    % 检验概率
    if abs(sum(prob) - 1) > 1e-6
        error('概率之和不为1！');
    end
    n = length(prob);

    % 降序排列
    [p, ~] = sort(prob, 'descend');

    % 构建霍夫曼树
    node_prob  = zeros(1, 2*n);
    node_left  = zeros(1, 2*n);
    node_right = zeros(1, 2*n);

    node_prob(1:n) = p;
    active  = 1:n;%构建还未合并的节点列表
    next_id = n + 1;

    while length(active) > 1
        probs_active = node_prob(active);%找到最小的两个概率
        [~, order]   = sort(probs_active);
        a = active(order(1));
        b = active(order(2));

        node_prob(next_id)  = node_prob(a) + node_prob(b);  %合并为新节点
        node_left(next_id)  = b;  % 较大概率编0
        node_right(next_id) = a;  % 较小概率编1

        active  = [active(order(3:end)), next_id];  %删除原节点加入新节点
        next_id = next_id + 1;
    end
    root = active(1);%根节点

    % 迭代回溯赋码字
    codes = cell(1, 2*n);
    codes{root} = '';
    stack = root;%待处理的栈
    while ~isempty(stack)
        cur = stack(end);%栈顶元素
        stack(end) = [];%删除栈顶元素
        if node_left(cur) == 0%无子节点直接跳过
            continue  
        end
        codes{node_left(cur)}  = [codes{cur}, '0'];
        codes{node_right(cur)} = [codes{cur}, '1'];
        stack = [stack, node_left(cur), node_right(cur)];%把两个子节点压入栈底
    end

    % 计算
    code_len = cellfun(@length, codes(1:n));%码长
    avg_len  = sum(p .* code_len);%平均码长
    entropy  = -sum(p .* log2(p));%熵
    eta      = entropy / avg_len * 100;%编码率

    % 结果
    fprintf('%-8s %-14s %-8s\n', 'p(i)', 'words', 'n');
    for i = 1:n
        fprintf('%-8.2f %-14s %-8d\n', p(i), codes{i}, code_len(i));
    end
    fprintf('\n平均码长  L   = %.4f bit/符号\n', avg_len);
    fprintf('信源熵    H   = %.4f bit/符号\n', entropy);
    fprintf('编码效率  eta = %.2f%%\n', eta);

     % 解码
    test_bits = codes{1};
    cur = root;
    for k = 1:length(test_bits)
        if test_bits(k) == '0'
            cur = node_left(cur);
        else
            cur = node_right(cur);
        end
    end
    fprintf('\n解码："%s" → 符号 %d（概率 %.2f）\n', test_bits, cur, p(cur));
end