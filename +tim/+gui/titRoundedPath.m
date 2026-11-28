function [x,z,plan] = titRoundedPath(from,to,assemblyHeight,time)
% TIT v3.1 lift, rounded traverse and insertion. Distances are millimetres.
% The higher crossing tier clears first and lands last.
distance = abs(to-from);
moving = find(distance>0);
level = zeros(size(distance));
for j = 1:numel(moving)
    c = moving(j);
    earlier = moving(1:j-1);
    crosses = (from(c)-from(earlier)).*(to(c)-to(earlier)) < 0;
    level(c) = min(setdiff(1:numel(moving),level(earlier(crosses))));
end
mix = min(1,max(0,(max(distance)-20)/136.4));
rx = min(32,(.42-.07*mix)*distance);
rz = (8.4+12*mix)*(level>0);
lift = level*(assemblyHeight+27);
top = distance-2*rx;

% A quartic Bezier has collinear first and last three control points:
% (0,0), (0,k), (0,1), (1-k,1), (1,1). Its tangent and zero curvature
% match the vertical and horizontal straight sections at both ends.
u = linspace(0,1,1025).';
k = .24;
shape = @(v) v.^3.*(4*(1-k)+(4*k-3)*v);
slope = @(v) v.^2.*(12*(1-k)+4*(4*k-3)*v);
arcTable = cumtrapz(u,hypot(slope(u).*rx,slope(1-u).*rz));
arc = arcTable(end,:);
lengths = 2*(lift+arc)+top;
fps = 60;
rampSeconds = .18;
intervals = max(1,ceil((max(lengths)/145+rampSeconds)*fps));
duration = intervals/fps;
% Ties on a crossing tier favour the longer move, then source seat order.
delay = zeros(size(distance));
if numel(moving)>1
    [~,order] = sortrows([-level(moving).' -distance(moving).' from(moving).']);
    delay(moving(order)) = linspace(0,.16+.09*mix,numel(moving));
end
start = delay;
finish = duration-.85*delay;
timeSec = min(1,max(0,time(:)))*duration;
x = repmat(from,numel(timeSec),1);
z = zeros(size(x));
joins = zeros(4,numel(from));
for c = moving
    travelTime = finish(c)-start(c);
    ramp = min(rampSeconds,travelTime/4);
    cruise = lengths(c)/(travelTime-ramp);
    t = min(travelTime,max(0,timeSec-start(c)));
    near = max(0,min(t,travelTime-t));
    % Raised-cosine speed joins rest and cruise with zero acceleration.
    s = cruise*(near-ramp/2);
    soft = near<ramp;
    h = near(soft)/ramp;
    s(soft) = cruise*ramp/2*(h-sin(pi*h)/pi);
    vertical = s<=lift(c);
    bend = ~vertical & s<lift(c)+arc(c);
    flat = ~vertical & ~bend;
    offset = zeros(size(s));
    z(vertical,c) = s(vertical);
    q = interp1(arcTable(:,c),u,s(bend)-lift(c),'pchip');
    offset(bend) = rx(c)*shape(q);
    z(bend,c) = lift(c)+rz(c)*(1-shape(1-q));
    offset(flat) = rx(c)+s(flat)-lift(c)-arc(c);
    z(flat,c) = lift(c)+rz(c);
    inbound = t>travelTime/2;
    offset(inbound) = distance(c)-offset(inbound);
    x(:,c) = from(c)+sign(to(c)-from(c))*offset;
    % Every corner is beyond the seat ramp (straight extraction clears PT-073).
    first = [lift(c);lift(c)+arc(c)]/cruise+ramp/2;
    joins(:,c) = (start(c)+[first;travelTime-flipud(first)])/duration;
end
plan = struct('fps',fps,'intervals',intervals,'rampSeconds',rampSeconds, ...
    'startSeconds',start,'finishSeconds',finish,'length',lengths, ...
    'rx',rx,'rz',rz,'height',lift+rz,'joins',joins);
end
