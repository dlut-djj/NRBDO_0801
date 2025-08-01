function X = transform_NP1_inv(A,Q,u,eph,mu)
X = ((A^(0.5)*Q')^(-1)*u.*eph)+mu;
end
                                