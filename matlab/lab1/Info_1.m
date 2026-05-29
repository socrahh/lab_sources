% 实验一：信源熵与联合熵计算
clc
sources = {
   [1/2,1/2];
   [1/3,1/3,1/3];
   [0.4,0.2,0.3,0.05,0.05];
   [0.4,0.18,0.1,0.1,0.07,0.06,0.05,0.04];
   [0.32,0.25,0.17,0.1,0.07,0.05,0.03,0.01];
};
for i = 1:length(sources)
    p = sources{i};
    % 去除概率为零的符号
    p(p == 0) = [];
    % 检验概率
    if abs(sum(p) - 1) > 1e-6
        error('概率之和不为1');
    end
    % 计算熵
    H = -sum(p .* log2(p));
    fprintf('p%d\t\t%.4f\n', i, H);
end

% 绘制二元单符号离散信源熵变化曲线
p = 0:0.01:1;
H_binary = -p.*log2(p) - (1-p).*log2(1-p);

figure;
plot(p, H_binary, 'LineWidth', 2);
xlabel('概率 p');
ylabel('熵 H(p) (bit/符号)');
title('二元单符号离散信源熵曲线');
grid on;