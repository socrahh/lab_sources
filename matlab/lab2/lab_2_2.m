%%   方法二：Blahut-Arimoto 迭代法（适用于任意信道）
clear; clc;
format short
% 定义三个实验信道矩阵
P1 = [1/3 1/6 1/2; 1/6 1/2 1/3; 1/2 1/3 1/6]; % 对称信道
P2 = [0.5 0.3 0.2; 0.3 0.5 0.2];             % 准对称信道
P3 = [0.6 0.3 0.1; 0.1 0.7 0.2];             % 非对称信道

% 迭代精度（Blahut-Arimoto 终止条件）
e = 0.01;
P_set   = {P1, P2, P3};
for k = 1:3
    P = P_set{k};
    fprintf('#  信道 %d：%s\n', k);
    fprintf('转移概率矩阵 P =\n');
    disp(P);

    [r, s] = size(P);          % r = 输入数, s = 输出数
    clear Pa Paa a s1
    %设置初始值为等概率分布
    for i = 1:r
        Pa(i) = 1.0 / r; % 初始输入概率分布
        Paa(i) = Pa(i); % 最佳概率分布
    end
    
    count = 0; % 初始迭代次数为 0
    
    % 记录迭代开始时间
    start_time = tic;
    
    while true
        Pb = Paa * P; % 输出概率分布

        for i = 1:r
            a(i) = 0;
            for j = 1:s
                if P(i, j) == 0
                    a(i) = a(i) + 0;
                else
                    a(i) = a(i) + P(i, j) * log(P(i, j) / Pb(j)); % 计算 a(i)
                end
            end
        end
    
        % 计算 s1(i)
        s1 = exp(a);
    
        s2 = Paa * s1'; % 计算 ΣPaa(i) * s1(i)
    
        C1 = log(s2); % 计算 C(n+1, n)
        C2 = log(max(s1)); % 计算 C'(n+1, n)
        count = count + 1;
    
        if abs(C1 - C2) < e
            C = 1.433 * C1; % 将信道容量的单位变为 bit
            break;
        else
            % 重新调整输入概率分布
            for i = 1:r
                Paa(i) = (Paa(i) * s1(i)) / s2;
            end
        end
    end
    
    % 计算迭代时间
    elapsed_time = toc(start_time);
    
    % 显示结果
    fprintf('初始均匀输入概率分布:\n');
    disp(Pa);
    fprintf('最佳输入概率分布:\n');
    disp(Paa);
    fprintf('信道容量: %.6f bit/符号\n', C);
    fprintf('输出概率分布:\n');
    disp(Pb);
    fprintf('迭代次数: %d\n', count);
    fprintf('耗时: %.4f 秒\n', elapsed_time);
end
