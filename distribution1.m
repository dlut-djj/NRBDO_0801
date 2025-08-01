function [mu,sigma,type,Q,A,eph,W,pf,Um] = distribution1(np,Xall,X,sig,mu0,type0,sigma0,sigplot,i,mm)
%Xall:数据全集，X：构建椭球的样本集合，type0:构建椭球的方法，sigma0样本协方差矩阵（全局的），mu0均值向量(全局的)
%Q:椭球特征向量矩阵；A：椭球特征值矩阵；type:椭球构建方法，eph:每个样本的权重向量（重要程度）,W:椭球几何矩阵，Pf:椭球构建的失效概率(有多少样本不在其中)
sigma=sigma0;Q=[];A=[];eph=[];
dim=size(X,2);
if np==1
    type=4;
    mu  =  mu0;
    if sig==1
       %% 最小体积椭球
        [W,Um] = MinVolEllipse(X', 1e-3);
        pf=calPf(X,W,Um,Xall,sigma0,sig,sigplot,i,mm,mu);
    elseif sig==2
        %% 姜潮CCC方法      不知道真实区间无法实现 已有样本的完全包络
        [W,midx]=CCC_JC_4D(X,dim);
        pf=calPf(X,W,midx,Xall,sigma0,sig,sigplot,i,mm,mu);
    elseif sig==3
        %% 姜潮SCC方法     计算相关系数时候 不用均值而用中点
        [W,midx]=SCC_JC_4D(X,dim); 
        pf=calPf(X,W,midx,Xall,sigma0,sig,sigplot,i,mm,mu);
    elseif sig==4
        %% ZhaoGang论文 SCC
        miux=mean(X);
        Radisx=(max(X)-min(X))/2;
        Cx=corrcoef(X);
        aL=-0.9;aU=5;x0=0;
        cons5=@(x)consfmincon_zg(x,X,miux,Radisx,Cx,dim);
        objv5=@(x)objV(x,Radisx);

        options=optimset('display','off','algorithm','sqp','TolFun',1e-4,'TolCon',1e-4,'MaxIter',1e6); %,'TolCon',1e-4, ,'algorithm','sqp','GradObj','on','GradConstr','on',
        [xl,~,~,~] = fmincon(objv5,x0,[],[],[],[],aL,aU,cons5,options);
        
        ceq=[];Radius=[];
        c=zeros(length(X),1);
        for i=1:dim
            Radius=[Radius,Radisx(i)*(1+xl)];
        end 
        
%         Radius=[Radisx(1)*(1+xl),Radisx(2)*(1+xl)];
        W=diag(1./Radius)*inv(Cx)*diag(1./Radius); 
        pf=calPf(X,W,miux,Xall,sigma0,sig,sigplot,i,mm,mu);
    elseif sig==5
        %% Chebyshev包络
        miux=mean(X);
        covX=cov(X);
        C_qb=inv(covX);
        CI=0.95;
        emq=dim/(1-CI);
        W=C_qb/emq;
        pf=calPf(X,W,miux,Xall,sigma0,sig,sigplot,i,mm,mu);
    elseif sig==6
    %CCC_proposed
%         W=prps1(X,dim);
        W=prps2(X,dim);
        miux=mean(X);
        pf=calPf(X,W,miux,Xall,sigma0,sig,sigplot,i,mm,mu);

    end
    [Q, A]=eigs(W,5,'smallestabs');
    eph=ones(length(W),1);
else 
    mu  =  mu0;
    type = type0;
    sigma = sigma0;    
end
end