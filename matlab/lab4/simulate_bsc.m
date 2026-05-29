function [err, L] = simulate_bsc(G, H, E, C, m, p)
% 单次仿真：对给定的 m 和 p，返回译码错误组数 err 和总误比特数 L
% G: 生成矩阵, H: 校验矩阵, E: 伴随式-差错图样映射表
% C: 码字矩阵(4x5), m: 信息位总数, p: 信道错误概率

    err = 0;   % 译码错误的信息组数
    L = 0;     % 信道引入的误比特总数
    
    for i = 1:2:m
        % 随机生成 2 个信息位
        msg = randi([0, 1], 1, 2);
        
        % 编码为 5 位码字
        code = mod(msg * G, 2);
        
        % BSC 信道加噪
        trans = code;
        for j = 1:5
            if rand < p
                trans(j) = xor(trans(j), 1);   % 正确翻转
                L = L + 1;
            end
        end
        
        Rec = trans;
        
        % 伴随式 + 差错图样查表
        S = mod(Rec * H', 2);
        SI = S(1)*4 + S(2)*2 + S(3) + 1;
        e = E(SI, :);
        
        % 纠错
        decode = mod(Rec + e, 2);
        
        % 判断译码后的信息位是否正确
        if ~isequal(decode(1:2), msg)          % 对比原始发送的 msg
            err = err + 1;
        end
    end
end
