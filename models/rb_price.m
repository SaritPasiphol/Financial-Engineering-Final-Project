function [P, se, se_p] = rb_price(theta, F, D, T, K, is_call, X1, Z_perp)
% rough bergomi mc price
% theta = [xi0 H eta rho]

[ST, STa] = rb_sim(theta, T, F, X1, Z_perp);
[P, se, se_p] = euro_mc_price(ST, STa, F, D, K, is_call);
end
