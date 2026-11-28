function [g, shift] = throughGeometry(g, couplerLength)
%THROUGHGEOMETRY TIT-PT-012 replaces the specimen and both 18 mm adapters.
% Datum is the through coupler's upstream shoulder. Ports stay in their own
% bodies. shift is the downstream body's translation, including its load.
adapter = couplerLength / 2;
shift = couplerLength - adapter - g.xRear;
g.micPositions(1:2) = g.micPositions(1:2) + adapter - g.xFront;
g.micPositions(3:4) = g.micPositions(3:4) + shift;
g.xFront = 0;
g.xRear = couplerLength;
if isfield(g, 'note')
    g.note = 'TIT v3.1 with TIT-PT-012. The datum is the upstream shoulder of the empty through coupler.';
end
g = tim.app.roundGeometry(g);
end
