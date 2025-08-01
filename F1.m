function  fitness = F1(x,mux,Kriging_M,nonlcon,g_new)
%目标函数
input = [x,mux];
F = predictor(input,Kriging_M);
%约束函数
G = nonlcon(g_new);
G_c = G(:,1);
%适应度函数
if G<0
    fitness = F+1e10*abs(G_c);
else
    fitness = F;
end
