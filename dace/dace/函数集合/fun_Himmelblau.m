function y=fun_Himmelblau(xx)
%Himmelblau∫Ø ˝ ∂®“Â”Ú[-5 5]
   d=length(xx);
   for ii=1:d
       a(ii)=xx(ii)^4-16*xx(ii)^2+5*xx(ii);
   end
   y=mean(a);
end