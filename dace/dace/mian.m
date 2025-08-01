%% DACE+EI加点
clear all;
clc;
close all;
global  Ymin  dim  dmodel
%% 初始化+抽点
%问题维度
dim=16;
%目标函数
ObjFun=@NUD_sumpow1;
%定义域(±a)
Range=1;
%初始点数目
NumInitial =20;
%拉丁超立方 抽点
%InitialPoint=lhsdesign(NumInitial,dim)*Range*2-Range;
InitialPoint=lhsdesign(NumInitial,dim);
%标记所抽点
for i=1:NumInitial
    Y(i,1)=ObjFun(InitialPoint(i,:));
end
%% 参数
%克里金参数
theta=1*ones(1,dim);
lob=1E-8*ones(1,dim);
upb=100*ones(1,dim);
Kfun=@corrgauss;

%范围
%lo=-ones(dim,1) .* Range;
lo=-ones(dim,1) .* 0;
up=ones(dim,1) .* Range;

%最大加点数目
n=1000;
error=-1E-4;
%已算的点和标签
DataSet=InitialPoint;
DatasetLabel=Y;
%% 加点
tic
for i=1:n %迭代更新
    %建模
    [dmodel,~] = dacefit(DataSet, DatasetLabel, @regpoly0, Kfun,theta,lob,upb);
    
    Ymin=min(DatasetLabel);
    %不知道为什么需要Ymin
    EI=@(x)EI_KPCfit(x,dmodel,Ymin);
    
    %找最小的EI
    [EI_point,EI_value]=ga(EI,dim,[],[],[],[],lo,up);
    
    % 收敛准则 EI已经很小→收敛
    %EI为负
    if abs(EI_value)<=abs(error)
        break
    else
        %计算新点
        NewValue=ObjFun(EI_point)
        %加入数据集
        DataSet=[DataSet;EI_point];
        DatasetLabel=[DatasetLabel;NewValue];
        OptEI(i,1)=EI_value
        Opt(i,1)=min(DatasetLabel)
    end
end
%% 输出参数
time=toc;
fprintf('Time为 %8.5f\n',time)

%加点数
[X_Num]=size(DataSet,1);
JiaDianShu=X_Num-NumInitial;
fprintf('加点数为 %8.5f\n',JiaDianShu)

%最优点
Opt=min(DatasetLabel);
fprintf('最优解为 %8.5f\n',Opt)







