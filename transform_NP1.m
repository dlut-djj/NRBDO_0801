function u = transform_NP1(A,Q,X,eph,mu)
u = (A^(0.5)*Q')*(X-mu)'.*eph;
end
