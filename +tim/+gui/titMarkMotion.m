function m = titMarkMotion(ax,M,from,to,moving)
% Sample the verified path at the output cadence; preserve every crossing tier.
m.used=find(from>0); m.moving=moving;
x0=M.portX(from(m.used)); x1=M.portX(to(m.used));
[~,~,m.plan]=tim.gui.titRoundedPath(x0,x1,M.assemblyHeight,0);
m.fps=m.plan.fps; m.s=linspace(0,1,1+m.plan.intervals).';
[m.x,m.z]=tim.gui.titRoundedPath(x0,x1,M.assemblyHeight,m.s);
% Dense samples trace the same rounded corners between output frames.
sub=4; m.samplesPerFrame=sub;
[m.trailX,m.trailZ]=tim.gui.titRoundedPath(x0,x1,M.assemblyHeight,linspace(0,1,sub*(numel(m.s)-1)+1));
% Put the triangle in the camera plane and centre it over the actual SMB.
forward=ax.CameraTarget-ax.CameraPosition;
forward=forward/norm(forward);
right=cross(forward,ax.CameraUpVector); right=right/norm(right);
up=cross(right,forward);
baseOffset=10.8; halfWidth=6.0; referenceLift=5.2; tipLift=6.6;
% Clip BOTH ends of every trail at the projected base of the head.
m.cutLift=referenceLift+baseOffset/max(up(3),.25)+.7;
P=tim.gui.palette();
m.firstTrail=zeros(size(m.used)); m.lastTrail=m.firstTrail;
m.trail=gobjects(1,numel(moving)); m.arrow=m.trail;
for j=1:numel(moving)
    c=moving(j); col=.88*P.ch(c,:); y=-10-2*c;
    m.trail(j)=line(ax,nan,y,nan,'LineStyle','--', ...
        'Color',col,'LineWidth',1.8,'Tag','calPath','UserData',c);
    i=find(m.used==c,1);
    above=find(m.trailZ(:,i)>=m.cutLift);
    m.firstTrail(i)=max(1,above(1)-1);
    m.lastTrail(i)=min(size(m.trailZ,1),above(end)+1);
    tip=[M.portX(to(c)),0,M.zHandle+tipLift];
    base=[M.portX(to(c)),0,M.zHandle+referenceLift]+baseOffset*up;
    v=[base-halfWidth*right; base+halfWidth*right; tip];
    m.arrow(j)=patch(ax,v(:,1),v(:,2),v(:,3),P.ch(c,:),'EdgeColor','none', ...
        'FaceLighting','none','Visible','off','Tag','calPathArrow','UserData',c);
end
end
