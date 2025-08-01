function [G,midx]=CCC_JC_4D(X,dim)

Radisx=(max(X)-min(X))/2;
midx=(max(X)+min(X))/2;%区间中点
Dx=diag(Radisx);

data=diag(inv(Dx))'.*(X-midx);
options=optimset('display','off','algorithm','sqp','TolFun',1e-6,'TolCon',1e-6,'MaxIter',1e6); %,'TolCon',1e-4, ,'algorithm','sqp','GradObj','on','GradConstr','on',
objv=@(x)objV(x,Radisx);
aL=-1+1e-3;aU=1-1e-3;
Um1=[0,0];
C=eye(dim);
for i=1:dim
    if i<dim
        ii=[i+1:1:dim];
        for j=1:length(ii)
            m=i;k=ii(j);
            data2=data(:,[m,k]);

            consk=@(x)cons_fmin_jc(x,data2);

            x1=0.2;
            [xm1,fval1,exitflag1,output1] = fmincon(objv,x1,[],[],[],[],aL,aU,consk,options);
            O1=output1.constrviolation;
            x2=0.5;
            [xm2,fval2,exitflag2,output2] = fmincon(objv,x2,[],[],[],[],aL,aU,consk,options);
            O2=output2.constrviolation;
            x3=0.8;
            [xm3,fval3,exitflag3,output3] = fmincon(objv,x3,[],[],[],[],aL,aU,consk,options);
            O3=output3.constrviolation;
            x4=-0.2;
            [xm4,fval4,exitflag4,output4] = fmincon(objv,x4,[],[],[],[],aL,aU,consk,options);
            O4=output4.constrviolation;
            x5=-0.5;
            [xm5,fval5,exitflag5,output5] = fmincon(objv,x5,[],[],[],[],aL,aU,consk,options);
            O5=output5.constrviolation;
            x6=-0.8;
            [xm6,fval6,exitflag6,output6] = fmincon(objv,x6,[],[],[],[],aL,aU,consk,options);
            O6=output6.constrviolation;

            Out=[O1,O2,O3,O4,O5,O6];
            xmm=[xm1,xm2,xm3,xm4,xm5,xm6];
            [~,ind]=min(Out);
            xm=xmm(ind);
            C(m,k)=xm;C(k,m)=xm;    
        end
    end

end
G=inv(Dx*C*Dx);
end
