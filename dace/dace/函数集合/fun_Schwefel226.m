function  y=fun_Schwefel(xx)
%Schwefel∫Ø ˝  ∂®“Â”Ú[-500,500]
   d=length(xx);
   for ii=1:d
       a(ii)=-xx(ii)*sin(sqrt(abs(xx(ii))));
   end
   y=sum(a);
end