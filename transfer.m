function X_trans = transfer(X,bd_lo,bd_up)
X_trans = X.*(bd_up-bd_lo)+bd_lo.*ones(size(X));
end