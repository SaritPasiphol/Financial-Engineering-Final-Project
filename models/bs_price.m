function P = bs_price(sigma, F, D, T, K, is_call)
% bs price of euro options, forward form

% inputs to columns
sigma = sigma(:);
F = F(:);
D = D(:);
T = T(:);
K = K(:);

% d1, d2
d1 = (1./(sigma.*sqrt(T))).*(log(F./K)+0.5*sigma.^2.*T);
d2 = d1-sigma.*sqrt(T);

% call and put prices
call_price = D.*(F.*normcdf(d1)-K.*normcdf(d2));
put_price = D.*(K.*normcdf(-d2)-F.*normcdf(-d1));
is_call = logical(is_call(:)) & true(size(call_price));
P = put_price;
P(is_call) = call_price(is_call);
end
