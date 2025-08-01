function U = fun_U(x)
global surrogate_model
[mu,~,sigma,~] = predictor(x,surrogate_model);
U = abs(mu)/sigma;
end