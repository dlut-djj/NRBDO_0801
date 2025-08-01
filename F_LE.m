function fitness  = F_LE(X,input,nonlcon_SLA,Kriging_LE,trans_inv)
%约束函数值
input_trans = trans_inv(input);%U空间中的点通过椭球模型转到X空间
input1 = [X,input_trans];
LE = predictor(input1,Kriging_LE);
G = nonlcon_SLA(input);
G_ceq = G(:,2);
%目标函数值
F =  0.4-LE;%F>0安全，找最不利性能值
%适应度函数值
if norm(G_ceq)>1e-4 %等式约束设置容差，超过容差惩罚
    fitness = F+1e10*abs(Geq);%LE失效，惩罚
else 
    fitness = F;%满足约束，即为目标函数值
end
end