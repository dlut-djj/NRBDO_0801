%% 1.参数化脚本
% 不确定性信息：[F,V,M,E11,E12] 区间？椭球？
% 设计变量：蒙皮厚度h 筋条厚度hj
% 工况:承载力Pcr>1.1E6、对数应变LE——0.004
% 概率约束：99.99%
clc;clear;close all
num = 0;g = 1e-5;g_new = 1e-5;tol =1e-3;num_opt = 0;
global kk
kk=1;%全局图像计数器
S_mean1 = 1.6E5;   S_mean2 = 8.5E3;
S_mean = [S_mean1,S_mean2];
CV_S = 0.05;%材料变异系数
sigma_S = S_mean*CV_S;
S_interval = [S_mean-4*sigma_S;S_mean+4*sigma_S];
path_data = 'data_zaihe//GL_ZW2.dat';
[F,V,M]= datatype_transform(path_data);
F = table2array(F);
V = table2array(V);
M = table2array(M)*1E3;
miu_F = mean(F);miu_V = mean(V);miu_M = mean(M);
sigma_F = std(F);sigma_V = std(V);sigma_M = std(M);
CV_F = sigma_F./miu_F;CV_V = sigma_V./miu_V;CV_M = sigma_M./miu_M;
CV_R = [CV_F,CV_V,CV_M];
R_mean = [8.217E5,5.1551E4,1.93585E8];
sigma_R = R_mean.*CV_R;
R_interval = [R_mean-4*sigma_R;R_mean+4*sigma_R];
% initial_kriging
%7个变量拉丁超立方抽样
num_initial = 70;
dim =7;
X = lhsdesign(num_initial,dim);

bd_up = [6,12,S_interval(2,:),R_interval(2,:)];%[蒙皮厚,筋条厚,E1,E2,F,V,M]
bd_lo = [3.5,8,S_interval(1,:),R_interval(1,:)];
%超参数
lob1 = 1e-4*ones(1,dim);
upb1 = 10*ones(1,dim);
theta1 = 10*ones(1,dim);
%转换函数
X_trans = transfer(X,bd_lo,bd_up);
[M,LE,Pcr] = simulator(X_trans);
%X空间-输出LE、M、Pcr的映射
[Kriging_M,~] = dacefit(X_trans,M,@regpoly1,@corrgauss,theta1,lob1,upb1);
[Kriging_LE,~] = dacefit(X_trans,LE,@regpoly1,@corrgauss,theta1,lob1,upb1);
[Kriging_Pcr,~] = dacefit(X_trans,Pcr,@regpoly1,@corrgauss,theta1,lob1,upb1);
%UQ
%基于概率均匀分布抽样生成1000组载荷样本，采用MVE最小体积椭球进行包络-标准化-归一化
tolerance = 1E-3;sig = 1;type0 = 4;np=1;%选定椭球构建方法1：最小体积椭球
sigplot=1;ii=1;mm=1;%控制是否绘制图形

sample_R = (R_interval(2,:)-R_interval(1,:)).*rand(1000,3)+R_interval(1,:).*ones(1000,3);
mu0_R = mean(sample_R, 1);%初始均值向
sigma0_R = std(sample_R);
n_samples = size(sample_R, 1);  % 总样本数
n_selected = round(n_samples * 0.8);  % 抽取的样本数
selected_idx = randperm(n_samples, n_selected);
sample_R1 = sample_R(selected_idx,:);  % 按列提取选中的样本
[mu_R,sigma_R,type,Q_R,A_R,eph,W_R,pf_R,Um_R] = distribution1(np,sample_R,sample_R1,sig,mu0_R,type0,sigma0_R,sigplot,ii,mm);
%%%%%%%%%%%%%%绘图区%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%绘制没转换前的椭球和散点数据
figure
Ellipse_plot(W_R,Um_R,30)
hold on
scatter3(sample_R(:,1),sample_R(:,2),sample_R(:,3),"b")
%转换单位球
u_R = transform_NP1(A_R,Q_R,sample_R,eph,mu_R);
%绘制转换后的椭球和散点数据
figure
scatter3(u_R(1,:),u_R(2,:),u_R(3,:),"b")
hold on
danweiqiu()
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%基于概率均匀分布抽样生成100组材料样本，基于最小体积椭圆进行包络-标准化-归一化
sample_S = (S_interval(2,:)-S_interval(1,:)).*rand(100,2)+S_interval(1,:).*ones(100,2);
n_samples1 = size(sample_S, 1);  % 总样本数
n_selected1 = round(n_samples1 * 0.8);  % 抽取的样本数
selected_idx1 = randperm(n_samples1, n_selected1);
sample_S1 = sample_S(selected_idx1,:);  % 按列提取选中的样本
mu0_S = mean(sample_S, 1);%初始均值向
sigma0_S = std(sample_S);
[mu_S,sigma_S,type,Q_S,A_S,eph,W_S,pf_S,Um_S] = distribution1(np,sample_S,sample_S1,sig,mu0_S,type0,sigma0_S,sigplot,ii,mm);
%%%%%%%%%%%%%%绘图区%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%绘制没转换前的椭球和散点数据
figure
Ellipse_plot(W_S,Um_S,30)
hold on
scatter(sample_S(:,1),sample_S(:,2),"b")
%转换单位球

u_S = transform_NP1(A_S,Q_S,sample_S,eph,mu_S);
%绘制转换后的椭球和散点数据
figure
scatter(u_S(1,:),u_S(2,:),"b")
hold on
danweiqiu()
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%椭球合并
sample_interval=[S_interval,R_interval];
sample = (sample_interval(2,:)-sample_interval(1,:)).*rand(1000,5)+sample_interval(1,:).*ones(1000,5);
mu0 = mean(sample, 1);%初始均值向
sigma0 = std(sample);
n_samples2 = size(sample, 1);  % 总样本数
n_selected2 = round(n_samples2 * 0.8);  % 抽取的样本数
selected_idx2 = randperm(n_samples2, n_selected2);
sample1 = sample(selected_idx2,:);  % 按列提取选中的样本
[mu,sigma,type,Q,A,eph,W,pf,Um] = distribution1(np,sample,sample1,sig,mu0,type0,sigma0,sigplot,ii,mm);
u = transform_NP1(A,Q,sample,eph,mu);
trans_inv = @(u)transform_NP1_inv(A,Q,u,eph,mu);%椭球逆转换函数
%%%%%%%%%%%%%%%%%%%%%%%
% 代理模型+智能优化设计
%G(X,Y)->G(U,V)
%外层循环：确定性优化：min f(x)质量最小
%内层循环：可靠性分析：min η1 = norm（u） s.t.g1(u，X)<=0&g2(u,X)<=0 if η1>=1失效概率满足
%ga 优化
%%%%%优化N_RBDO
x = [9.5/2,10];
mux = [mu_S,mu_R];
xmma = mux;
while 1
    lb = [3.5,8];
    ub = [6,12];
    nonlcon = @(g)cons1(g);%失效概率指标是否满足条件
    f1 = @(x)F1(x,xmma,Kriging_M,nonlcon,g_new);%适应度函数：外层优化目标：质量最小，约束目标：SLA满足可靠性指标
    options = optimoptions('ga', 'PlotFcn', @gaplotbestf,'MaxGenerations',100,'PopulationSize',500);
    if num_opt == 0%首先在均值点处进行内层可靠度分析
    else
    [xmma1,f0val1,exitflag1,output1,population1,scores1] = ga(f1,2,[],[],[],[],lb,ub,[],options);
    num_opt = num_opt+1;%记录优化执行次数
    end
    %%%%%分析N_SLA
    while 1
        nonlcon_SLA = @(input)cons(input);%内层约束函数
        f_Pcr = @(input)F_Pcr(xmma1,input,nonlcon_SLA,Kriging_Pcr,trans_inv);%适应度函数：评估非概率可靠性指标η；可靠性分析：min η1 = norm（u） s.t.g1(u，X)<=0&g2(u,X)<=0 if η1>=1失效概率满足
        f_LE =  @(input)F_LE(xmma1,input,nonlcon_SLA,Kriging_LE,trans_inv);
        lb_sla = -1*ones(1,5);%size(1*5)
        ub_sla = ones(1,5);
        options = optimoptions('ga', 'PlotFcn', @gaplotbestf,'MaxGenerations',100,'PopulationSize',500);
        [xmma_Pcr,f0val_Pcr,exitflag_Pcr,output_Pcr,population_Pcr,scores_Pcr] = ga(f_Pcr,5,[],[],[],[],lb_sla,ub_sla,[],options);
        [xmma_LE,f0val_LE,exitflag_LE,output_LE,population_LE,scores_LE] = ga(f_LE,5,[],[],[],[],lb_sla,ub_sla,[],options);
        %最小性能即为最危险性能
        if f0val_Pcr < f0val_LE
            xmma = xmma_Pcr;
            f0val = f0val_Pcr;
        else
            xmma = xmma_LE;
            f0val = f0val_LE;
        end
        %U学习函数更新极限状态曲面和方差较大的点
        xnews = U_Addpoint(Kriging_LE,Kriging_Pcr);
        [M_news,LE_news,Pcr_news] = simulator_new(xnews);%计算真实响应M_new,LE_new,Pcr_new   %%待补充
        %%%%%%%%%%%更新代理模型%%%%%%%%%%%%%%%%%%%%%%%%
        M = [M;M_news];
        LE = [LE;LE_news];
        Pcr = [Pcr;Pcr_news];
        [Kriging_M,~] = dacefit(X,M,@regpoly1,@corrgauss,theta1,lob1,upb1);
        [Kriging_LE,~] = dacefit(X,LE,@regpoly1,@corrgauss,theta1,lob1,upb1);
        [Kriging_Pcr,~] = dacefit(X,Pcr,@regpoly1,@corrgauss,theta1,lob1,upb1);
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        g =g_new ;
        g_new =f0val;
        %极限状态函数在当前优化点是否收敛（收敛准则）
        if (g_new(1)-g(1))/g_new(1)<=0.03&&(g_new(2)-g(2))/g_new(2)<=0.03
            num = num+1;
        else
            num = 0;
        end
        if num == 3
            g_new = f0val;
            break
        end
    end
end