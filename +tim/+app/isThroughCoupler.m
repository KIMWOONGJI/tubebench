function mounted = isThroughCoupler(g, drawing)
%ISTHROUGHCOUPLER True for the empty fixture, including its nominal length.
% Older saved drawings have no fixture flag. A specimen can also be 36 mm.
mounted = isfield(drawing, 'throughCouplerMounted') && drawing.throughCouplerMounted && ...
    tim.app.isTitDrawing(drawing) && abs(g.xRear - g.xFront - drawing.specimenSectionLength) < 1e-9;
end
