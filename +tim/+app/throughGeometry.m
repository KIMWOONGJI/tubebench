function [g, shift] = throughGeometry(g, couplerLength, drawing)
%THROUGHGEOMETRY TIT-PT-012 replaces the specimen and both specimen adapters.
% Datum is the through coupler's upstream shoulder. Ports stay in their own
% bodies. shift is the downstream body's translation, including its load.
adapter = couplerLength / 2;  % original v3.1 fixture
if nargin >= 3 && strcmp(drawing.model, 'TIT v3.5'), adapter = drawing.flangeThickness; end
shift = couplerLength - adapter - g.xRear;
g.micPositions(1:2) = g.micPositions(1:2) + adapter - g.xFront;
g.micPositions(3:4) = g.micPositions(3:4) + shift;
g.xFront = 0;
g.xRear = couplerLength;
if isfield(g, 'note')
    g.note = 'Tube with TIT-PT-012. The datum is the upstream shoulder of the empty through coupler.';
end
g = tim.app.roundGeometry(g);
end
