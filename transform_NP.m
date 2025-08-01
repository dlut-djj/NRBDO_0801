function [u,gu] = transform_NP(xxran,gx,type,mu,sigma,Q,A,eph)
[nn,nr] = size(xxran);
u = zeros(nn,1);
gu = zeros(nn,1);
if type==4   %non-probality       
    % dq=((A^(0.5)*Q')^(-1)) .*eph;
    % gu=(gx*dq)';
    xxran = ((A^(0.5)*Q')^(-1)*u.*eph)+mu;
else
    for i = 1:1:nn
        t = type(i);
        if t==1
            u(i)=(xxran(i)-mu(i))/sigma(i);
            gu(i)=gx(i)*sigma(i);
        elseif t==2
            sln = sqrt(log(1+(sigma(i)/mu(i))^2));
            mln = log(mu(i))-sln^2/2;
            cdfx = logncdf(xxran(i),mln,sln);
            pdfx = lognpdf(xxran(i),mln,sln);
            nc = norminv(cdfx);
            sigmaxx =normpdf(nc)/pdfx;
            muxx = xxran(i)-nc*sigmaxx;
            u(i) = (xxran(i)-muxx)/sigmaxx;
            gu(i) = gx(i)*sigmaxx;
        elseif t==3
            aev = sqrt(6)*sigma(i)/pi;
            uev = -psi(1)*aev-mu(i);
            cdfx = 1-evcdf(-xxran(i),uev,aev);
            pdfx = evpdf(-xxran(i),uev,aev);
            nc = norminv(cdfx);
            sigmaxx = normpdf(nc)/pdfx;
            muxx = x-nc*sigmaxx;
            u(i) = (xxran(i)-muxx)/sigmaxx;
            gu(i) = gx(i)*sigmaxx;


        end
    end
end

end
