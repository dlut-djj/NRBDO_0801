clear all;close all; clc
names = {"zhuiti","zikongcang","zaihecang","touzhao","kongzhicang"};
%%  用户输入
start_num = 0;%是否为第一次运行，第一次运行为0，初始化结构体否则在此基础上继续写
%start_num = 1：zhuiti的清空重新算；start_num = 2：zikongcang的清空重新算；依次类推
name_rbdo = 1;%zhuiti
%% step1:初始化结构体参数
% 初始化舱段结构体包含5个舱段
if start_num == 0
    cangduan = struct();
    surrogate_model_krig = struct();
    parameters = struct();
    %对每个舱段创建一个结构体
    for i = 1:length(names)
        name = names{i};
        cangduan.(name) = struct('surrogate_model_krig', surrogate_model_krig,'parameters', parameters);
    end
else 
    load("data_report\cangduan.mat","cangduan")
    for i =1:length(names)
        cangduan.(names{i}).surrogate_model_krig = struct();
        cangduan.(names{i}).parameters = struct();
    end
end
%% step2:不确定性量化
cangduan = uncertain_lianghua(cangduan,name_rbdo,names);%载荷不确定性量化和概率分布99.99%上下界
global type_gailv
type_gailv = [2,5,6];%1:正态分布2:威布尔分布5:一般概率密度函数
%材料不确定性量化
E = [76800;76100];%弹性模量
Rm = [438;412];%屈服强度
Rp = [376;273];%抗拉强度
A = [0.0345;0.010];%延伸率
force_angle = [360;0];%弯矩方向
cangduan.(names{name_rbdo}).UQ.non_interval_qujian_num = length([E,Rm,Rp,A,force_angle]);
%写入非设计变量上下界excel中
zhouli_bd = [cangduan.(names{name_rbdo}).UQ.zhouli.quantileValue_up;cangduan.(names{name_rbdo}).UQ.zhouli.quantileValue_lo];
wanju_bd = [cangduan.(names{name_rbdo}).UQ.wanju.quantileValue_up;cangduan.(names{name_rbdo}).UQ.wanju.quantileValue_lo];
jianli_bd = [cangduan.(names{name_rbdo}).UQ.jianli.quantileValue_up;cangduan.(names{name_rbdo}).UQ.jianli.quantileValue_lo];
non_variable_write = [E,Rm,Rp,A,force_angle,zhouli_bd,wanju_bd,jianli_bd];
T = array2table(non_variable_write, 'VariableNames', {'E', 'Rm', 'Rp', 'A','force_angle', 'zhouli_bd', 'wanju_bd', 'jianli_bd'});
writetable(T,strcat('data_report//non_variable_bd.xlsx'),"Sheet",names{name_rbdo},'Range', 'B1');
clear E Rm Rp A jianli_bd zhouli_bd wanju_bd T force_angle
%% 数据处理
deter_opt_variable = readtable('data_report//deter_variable_bd.xlsx',"Sheet",names{name_rbdo});
deter_opt_upb = table2array(deter_opt_variable(1,2:end));%确定性设计变量上界
deter_opt_lob = table2array(deter_opt_variable(2,2:end));%确定性设计变量下界
deter_opt_upb_lob = [deter_opt_upb;deter_opt_lob];
random_opt_variable = readtable('data_report//random_variable_bd.xlsx',"Sheet",names{name_rbdo});
if isempty(random_opt_variable)
    random_opt_upb_lob =[];
else
    random_opt_upb = table2array(random_opt_variable(1,2:end));%不确定性设计变量上界
    random_opt_lob = table2array(random_opt_variable(2,2:end));%不确定性设计变量下界
    random_opt_upb_lob = [random_opt_upb;random_opt_lob];
end
non_opt_variable = readtable(strcat('data_report//non_variable_bd.xlsx'),"Sheet",names{name_rbdo});
non_opt_upb = table2array(non_opt_variable(1,2:end));%非设计变量上界
non_opt_lob = table2array(non_opt_variable(2,2:end));%非设计变量下界
non_opt_upb_lob = [non_opt_upb;non_opt_lob];
num_g = 2;
%% 定义结构体属性
rng(0)
para = cangduan.(names{name_rbdo}).parameters;
para.deter_opt_num =  length(deter_opt_upb_lob);%[蒙皮厚度，筋条高度，初始筋条厚度，初始筋条高度，pchip调控参数alpha1，pchip调控参数alpha2]
para.random_opt_num = 0;
para.random_non_opt_num = length(non_opt_upb_lob);%[轴力，剪力，弯矩，抗拉强度，屈服强度，延伸率，弹性模量] 
para.sample_initial_num = 10*(para.random_opt_num+para.deter_opt_num+para.random_non_opt_num);
para.input_initial_u = lhsdesign(para.sample_initial_num,para.random_opt_num+para.deter_opt_num+para.random_non_opt_num);
%约束函数个数
para.g_num = num_g;
para.surrogate_lob_upb = zeros(2,para.random_opt_num+para.deter_opt_num+para.random_non_opt_num);%初始化代理模型参数边界
para.surrogate_lob_upb = [random_opt_upb_lob,non_opt_upb_lob,deter_opt_upb_lob];
%区间变量维度：
index_non_interval = linspace(length(random_opt_upb_lob)+1,length(random_opt_upb_lob)+cangduan.(names{name_rbdo}).UQ.non_interval_qujian_num,cangduan.(names{name_rbdo}).UQ.non_interval_qujian_num);
para.index_non_interval = index_non_interval;
cangduan.(names{name_rbdo}).parameters = para;
save("data_report/tmp/cangduan_par_initial","cangduan")
%% step3：初始代理模型构建(目标函数+约束函数)
cangduan = initial_surrogate_data_combine(cangduan,name_rbdo,names);%参数化空间输入初始数据
cangduan = output_initial_cae(cangduan,name_rbdo,names);
cangduan = def_surrogate_model(cangduan,name_rbdo,names);
save("data_report/tmp/cangduan_surrogate_initial","cangduan")
%
load("data_report/tmp/cangduan_surrogate_initial","cangduan")

%% 代理模型新点
surrogate_model_krig1 = cangduan.(names{name_rbdo}).surrogate_model_krig;
surrogate_model_krig1.input_new_X = [];
surrogate_model_krig1.output_new_m = [];
surrogate_model_krig1.output_new_U = [];
surrogate_model_krig1.output_new_Pcr = [];
cangduan.(names{name_rbdo}).surrogate_model_krig = surrogate_model_krig1;
% %% ============ICBS位移代理模型加密====================
% surrogate_model_krig1 = cangduan.(names{name_rbdo}).surrogate_model_krig;
% dmodel_g = {surrogate_model_krig1.surrogate_model_maxU,surrogate_model_krig1.surrogate_model_Pcr};%约束函数代理模型
% dmodel_m = cangduan.(names{name_rbdo}).surrogate_model_krig.surrogate_model_m;
% dmodel_g1 = surrogate_model_krig1.surrogate_model_maxU;
% Sample = cangduan.zhuiti.surrogate_model_krig.input_initial_X;
% m_initial = cangduan.zhuiti.surrogate_model_krig.output_initial_m;
% num11 = 1000;index_11111 = 0;
% for i = 1:50
%     fun_jm = @(x)ICBS(x,dmodel_m,dmodel_g1,Sample,m_initial);
%     lb1 = cangduan.zhuiti.parameters.surrogate_lob_upb(2,:);
%     ub1 = cangduan.zhuiti.parameters.surrogate_lob_upb(1,:);
%     options = optimoptions('ga', 'PlotFcn', @gaplotbestf,'MaxGenerations',100,'PopulationSize',500);
%     [x_mi,ICBS1] = ga(fun_jm,11,[],[],[],[],lb1,ub1,[],options);
%     g1_pre = predictor(x_mi,dmodel_g{1});
%     cangduan = UpdataPoint(cangduan,name_rbdo,names,x_mi,num11);
%     num11 =num11+1;
%     g1_true = 0.8-cangduan.(names{name_rbdo}).surrogate_model_krig.output_new_U(end,:);
%     condition111 = abs((g1_true-g1_pre)/g1_true)
%     if condition111<=0.05
%         index_11111 = index_11111+1;
%     else 
%         index_11111 = 0;
%     end
%     if index_11111==3
%         break
%     end
% end
%% 中断调试
% surrogate_model_krig1.input_new_X  = importdata("data_report\new_sample\zhuiti\input\input_total.txt");
% total_output = importdata("data_report\new_sample\zhuiti\output\output_total.txt");
% surrogate_model_krig1.output_new_m =total_output(:,1);
% surrogate_model_krig1.output_new_U = total_output(:,2);
% surrogate_model_krig1.output_new_Pcr = total_output(:,4);
%%
%% 可靠度优化设计：RBDO:基于粒子群
fobj = @F1;%优化适应度函数
Max_iteration = 100; %最大迭代次数
pop_size=100;%种群数
pf_obj = 0.01;%目标失效概率：99.99%
%===============定义优化结构体=============================================
optimization = struct();
cangduan.(names{name_rbdo}).optimization = optimization;
optimization.fobj = fobj;
optimization.pop_size = pop_size;
optimization.pf_obj = pf_obj;
optimization.Max_iteration = Max_iteration;
%优化输入参数：
up_low_non_interval = cangduan.(names{name_rbdo}).parameters.surrogate_lob_upb(:,cangduan.(names{name_rbdo}).parameters.random_opt_num+1:cangduan.(names{name_rbdo}).parameters.random_opt_num+length(cangduan.(names{name_rbdo}).parameters.index_non_interval));
sigmaX_interval_non = (up_low_non_interval(1,:)-up_low_non_interval(2,:))/2;%区间非设计变量标准差
muX_interval_non = (up_low_non_interval(1,:)+up_low_non_interval(2,:))/2;  %区间非设计变量均值
sigma_prob_opt =[];%概率设计变量标准差
mu_zhouli = cangduan.zhuiti.UQ.zhouli.parameters(1);%正态分布轴力
sigma_zhouli = cangduan.zhuiti.UQ.zhouli.parameters(2);
mu_jianli = trapz(cangduan.(names{name_rbdo}).UQ.jianli.parameters(2,:), cangduan.(names{name_rbdo}).UQ.jianli.parameters(2,:) .* cangduan.(names{name_rbdo}).UQ.jianli.parameters(1,:));%正态分布均值
sigma_jianli = sqrt(trapz(cangduan.(names{name_rbdo}).UQ.jianli.parameters(2,:), (cangduan.(names{name_rbdo}).UQ.jianli.parameters(2,:) - mu_jianli).^2 .* cangduan.(names{name_rbdo}).UQ.jianli.parameters(1,:)));%正态分布标准差
mu_wanju = trapz(cangduan.(names{name_rbdo}).UQ.wanju.parameters(2,:), cangduan.(names{name_rbdo}).UQ.wanju.parameters(2,:) .* cangduan.(names{name_rbdo}).UQ.wanju.parameters(1,:));
sigma_wanju = sqrt(trapz(cangduan.(names{name_rbdo}).UQ.wanju.parameters(2,:), (cangduan.(names{name_rbdo}).UQ.wanju.parameters(2,:) - mu_wanju).^2 .* cangduan.(names{name_rbdo}).UQ.wanju.parameters(1,:)));
muX_prob_non = [mu_zhouli,mu_wanju,mu_jianli]; %概率非设计变量均值
muX_prob_opt = [];%概率设计变量均值
muX_interval_opt=[];
betat=norminv(1-1e-4);
sigma_prob_non = [sigma_zhouli,sigma_jianli,sigma_wanju]; %概率非设计变量标准差
cangduan.(names{name_rbdo}).optimization =  optimization;
x0 = ((deter_opt_upb_lob(1,:)+deter_opt_upb_lob(2,:))/2);
global kk num333
kk = 0;num333 = 0;num444 = 0;
xmma =[];f0val = [];exitflag = [];output =[];x_iter =[];mass =[];R =[];num1=0;Output =[];num3 =0;
index1 =0;
lb = [1.5,1.5,3];
ub= [4,7,7];u_mpp=zeros(3,2);uMPTP_interval_old=ones(1,5);
for gnum = 1:500
    % [PSO_Best_pos,Best_score_PSO,PSO_curve,PSO_point_curve]=...
    %     PSO(cangduan,names,name_rbdo,muX_interval_non,sigmaX_interval_non,muX_prob_non,sigma_prob_non,sigma_prob_opt,x0);
    % x0 = PSO_Best_pos';%当前迭代步的最优位置   
    dmodel_m = cangduan.(names{name_rbdo}).surrogate_model_krig.surrogate_model_m;
     %[xmma,f0val,exitflag,output] = fmincon(@(x) obj(x),xval,[],[],[],[],low,upp,@(x)PMA(x,xran,type,mu,sigma,betat,n,ns,npr,nnp,nfan),options)
   % 寻找区间最不利边界-结构可靠度评估-代理模型加点更新
    %===========step4: 寻找区间变量最不利点==========================
   MPTP_prob = [muX_prob_opt,muX_prob_non];MPTP_interval =[muX_interval_opt,muX_interval_non];%初始化最不利点
   MPTP_prob_total = MPTP_prob;MPTP_interval_total = MPTP_interval;
   max_inter = 30;
   x1 = [x0(1:cangduan.(names{name_rbdo}).parameters.random_opt_num),MPTP_prob]';
   [mu,sigma] = random2norm(cangduan,name_rbdo,names,x1);%随机转正态 
   while 1 
       num1 = num1+1;
       num2 = 0;
       num3 =num3+1;
       
        while  num2<=max_inter
        uMPTP_interval_old = (MPTP_interval(1,:)-muX_interval_non)./sigmaX_interval_non;
            num2 = num2+1;            
            if cangduan.(names{name_rbdo}).UQ.non_interval_qujian_num == 0
                LOW = [];
            else
                [xLow_non1,g_non1,exitflag1,output1] = MUP_search1(cangduan,name_rbdo,names,x0,MPTP_interval,MPTP_prob,mu,sigma);
%X0表示：当前迭代步设计变量均值);
            end
            %=============================MUP参数更新===========================
            %xLow_non11 = min(xLow_non1(1,:),xLow_non1(2,:));
            xLow_non11 = xLow_non1(1,:);
            MPTP_interval_total = [MPTP_interval_total;xLow_non11];%统计用x:g1,g2  y:iter1,iter2
            MPTP_interval = xLow_non11;%ASSA评估用
            umpp_old = u_mpp(:,1);
            %====================step5: 结构可靠度评估=======================
           [fval,x_MPTP_prob,u_mpp] = ASSA(cangduan,name_rbdo,names,x0,MPTP_prob,MPTP_interval,betat);%获得当前迭代步概率变量的MPTP点
            %=============================ASSA参数更新===========================
            x_MPTP_prob = x_MPTP_prob(:,1)';
            MPTP_prob_total = [MPTP_prob_total;x_MPTP_prob];%统计用x:g1,g2  y:iter1,iter2
            MPTP_prob = x_MPTP_prob(end,:);%ASSA评估用
            MPTP = MPTP_prob_total(end,:);
            MPTP_old=MPTP_prob_total(end-1,:);
            umpp_new = u_mpp(:,1);
            uMPTP_interval_new = (MPTP_interval(1,:)-muX_interval_non)./sigmaX_interval_non;

            %当前优化迭代步 最不利区间变量和随机变量取值收敛
            if abs(norm(umpp_new-umpp_old)/norm(umpp_old))<3e-2&&abs(norm(uMPTP_interval_new-uMPTP_interval_old)/norm(uMPTP_interval_new))<3e-2
                index1 = index1+1;
                break
            end
        end
        index1
        surrogate_model_krig1 = cangduan.(names{name_rbdo}).surrogate_model_krig;
        dmodel_g = {surrogate_model_krig1.surrogate_model_maxU,surrogate_model_krig1.surrogate_model_Pcr};%约束函数代理模型

        x1 = [MPTP_interval,MPTP_prob,x0(1:end)];
        g1_pre = predictor(x1,dmodel_g{1})
        g2_pre = predictor(x1,dmodel_g{2});
        cangduan = UpdataPoint(cangduan,name_rbdo,names,x1,num1);%MPTP处代理模型加点
        surrogate_model_krig1 = cangduan.(names{name_rbdo}).surrogate_model_krig;
        if num333==0
            g1_true = surrogate_model_krig1.output_new_U(end,:);
            g2_true = surrogate_model_krig1.output_new_Pcr(end,:);
            condition = abs((g1_true-g1_pre)/g1_true);
        else
            surrogate_model_krig1 = cangduan.(names{name_rbdo}).surrogate_model_krig;
            Pcr = [surrogate_model_krig1.output_initial_Pcr;surrogate_model_krig1.output_new_Pcr];
            U = [surrogate_model_krig1.output_initial_U;surrogate_model_krig1.output_new_U];
            g1_true = U(num333,:);
            g2_true = Pcr(num333,:);
            condition = abs((g1_true-g1_pre)/g1_true);
            num333 =0;
        end
        fileID2 = fopen("data_report\new_sample\zhuiti\output\output_error.txt",'a');
        fprintf(fileID2,'%d\n',condition);
        fclose(fileID2);
        random_opt_num = cangduan.(names{name_rbdo}).parameters.random_opt_num;
        deter_opt_num = cangduan.(names{name_rbdo}).parameters.deter_opt_num;
        % if num3 == 1
        %     preM = predictor(x0([1:random_opt_num,end+1-deter_opt_num:end]),dmodel_m);
        % else
        %     preM = nowM;
        % end
        % nowM = predictor(x0([1:random_opt_num,end+1-deter_opt_num:end]),dmodel_m);
        % condition_M = abs((nowM-preM)/nowM);
        % if condition_M>0.03
        %         cangduan = UpdataPoint(cangduan,name_rbdo,names,x1,num1);%MPTP处代理模型加点    
        % end
        R_tmp = normcdf(norm(u_mpp(:,end)));
        R_tmp1 = normcdf(norm(u_mpp(:,end-1)));
        if R_tmp~=0.9999
            break
        end
        % if R_tmp1~=0.9999
        %     break
        % end
        if kk>=3
            kk=0;
            [g1_true1,~,sigma1_true1,~] = predictor(x1,dmodel_g{1});
            [g2_true1,~,sigma2_true1,~] = predictor(x1,dmodel_g{2});
            fileID2 = fopen("data_report\new_sample\zhuiti\output\output_error.txt",'a');
            condition1 = sigma1_true1;
            fprintf(fileID2,'%d\n',condition1);
            fclose(fileID2);
            num3 = 0;
            fclose('all')
            break

        end
        if condition<=0.05%当前优化在MPTP点处准确
            num3=0;
            num444 = num444+1;
            fclose('all')
            if num444==3
                num444 = 0;
                break
            end
        else 
            num444 =0;
        end

   end
        % lb_opt = cangduan.zhuiti.parameters.surrogate_lob_upb(2,9:12);
        % ub_opt = cangduan.zhuiti.parameters.surrogate_lob_upb(1,9:12);
        dmodel_m = cangduan.(names{name_rbdo}).surrogate_model_krig.surrogate_model_m;
        nonlcon = @(x0)cons(x0,dmodel_g,MPTP_interval,MPTP_prob,cangduan,mu,sigma);
        fun2 = @(x0)F1(x0,dmodel_m,nonlcon);
        % options = optimoptions("fmincon",...
        % "Algorithm","interior-point",...
        % "EnableFeasibilityMode",true,...
        % "SubproblemAlgorithm","cg");
        %[xmma,f0val,exitflag,output] = fmincon(fun2,x0,[],[],[],[],lb_opt,ub_opt,nonlcon,options);%可靠度优化设计
        rng("default")
        options = optimoptions('ga', 'PlotFcn', @gaplotbestf,'MaxGenerations',100,'PopulationSize',500);
        [xmma,f0val,exitflag,output,population,scores] = ga(fun2,3,[],[],[],[],lb,ub,[],options);
        drawnow limitrate
        x0 = xmma;
        
        mass_tmp = f0val;
        Output_tmp = output;
        x_iter = [x_iter;x0];
        mass = [mass;mass_tmp];
        Output = [Output;Output_tmp];

        R = [R;R_tmp];
        x111 = [MPTP_interval,MPTP_prob];
        predictor([x111,x0],dmodel_g{1})
        fileID = fopen("data_report\new_sample\zhuiti\output\output_x0.txt",'a');
        for i =1:length(x111)            
            if i ==length(x111)
                fprintf(fileID,"%d\n",x111(i));
            else
                fprintf(fileID,'%d\t',x111(i));
            end
        end
        fclose('all');
    
end
function  m = F1(X0,model_m,nonlcon)
m = predictor(X0,model_m);%区间变量
if max(1e10*nonlcon(X0))>0
    m = m + 1e10*max(nonlcon(X0));
end
end
function [c,ceq] = cons(x,dmodel_g,MPTP_interval,MPTP_prob,cangduan,mu,sigma)
        % MPTP_prob1 = (MPTP_prob-mu')./sigma';
        % MPTP_interval_bd = cangduan.zhuiti.parameters.surrogate_lob_upb(:,cangduan.zhuiti.parameters.random_opt_num+1:5);
        % MPTP_interval1 = (MPTP_interval-MPTP_interval_bd(2,:))./(MPTP_interval_bd(1,:)-MPTP_interval_bd(2,:));
        x_cons= [MPTP_interval,MPTP_prob,x(1:end)];
        out_cons =[];
        for i =1:2
        out_cons_tmp = predictor(x_cons,dmodel_g{i});
        out_cons = [out_cons;out_cons_tmp];
        end
        %c = -out_cons*1e5;
        c =-out_cons;
        ceq =[];
end

