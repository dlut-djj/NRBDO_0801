function [c,ceq] = cons(input)
% Kriging 预测性能响应LE,Pcr
% 极限状态响应输出
% g1 = 0.04-LE;%g1>0安全
% g2 = Pcr-1.1E6;%g2>0安全
c =[];
%单位超椭球上
ceq = 1-norm(input);
end