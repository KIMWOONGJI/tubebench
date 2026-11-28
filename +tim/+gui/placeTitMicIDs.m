function placeTitMicIDs(M,channels,x,z)
% Axes-space labels follow physical channel centres. Spread adjacent IDs
% outwards only while their labels or assemblies share the same height.
for j=1:numel(channels)
    dx=x(j)-x; dz=z-z(j);
    near=max(0,1-max([zeros(size(dz));-dz-24;dz-57],[],1)/30);
    shift=sum(sign(dx).*max(0,(46-abs(dx))/2).*near);
    clearance=0;
    if M.isTitCalibration
        blend=max(0,1-z(j)/50);
        clearance=12*blend^2*(3-2*blend);
    end
    M.micLabel(channels(j)).Position=[x(j)+shift,-28,M.zHandle+16+z(j)+clearance];
end
end
