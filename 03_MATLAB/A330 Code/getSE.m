% NO CHANGES IN THIS WHOLE THING

function SE = getSE(mdot_f)

% Calculate flight time per kilogram of fuel (s/kg).
SE = 1/mdot_f;

if mdot_f <=0 || ~isfinite(SE)
    SE = NaN;
end

end