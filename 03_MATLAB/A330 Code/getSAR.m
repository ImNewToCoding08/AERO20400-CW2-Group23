% ############## NO CHANGES IN THIS WHOLE THING

function SAR = getSAR(V, mdot_f)

% If fuel flow is zero or negative, SAR cannot be calculated reliably.
if mdot_f<=0
    SAR = NaN;
else
    SAR =V/mdot_f;
    if ~isfinite(SAR) || SAR<=0
        SAR = NaN;
    end
end
