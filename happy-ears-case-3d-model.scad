//$fn=5;

delta=0.01;
twodelta=[2*delta,2*delta,2*delta];

cavity=[15,32,11];
wall=2;
outside=cavity+2*[wall,wall,wall];
corner_r=2;

// Width of full height section.
wfh=4;

// width of parital height section.
wph=outside[0]-wfh;

// Material to remove for adjacent interlocking geometry.
overlapgap=.03;

rail_h=4;
rail_engage_h=1;
rail_sink_h=rail_h-rail_engage_h;
rail_engage_w=1;

bump_r=1;
bump_h=.5;
bump_w=1.5;
bump_inset_x=1;
bump_inset_y=5;

module container() {
    difference() {
        // Outside box.
        translate([1,1,1])
        minkowski() {
            $fn=20;
            cube(outside-[wall,wall,wall]);
            sphere(1);
        }

        // Remove central cavity.
        translate([wall,wall,wall])
            cube(cavity);

        // Remove top portion of the box.
        translate([wfh,-delta,outside[2]/2-rail_h+rail_sink_h])
            cube(outside+twodelta);

        // Remove right portion of the box.
        translate([outside[0]-wfh,-delta,-delta])
            cube(outside+twodelta);
  }
}

module railseed(length) {
    translate([0,length,0])
    rotate([90, 0, 0])
    linear_extrude(length)
        offset(-overlapgap)
        polygon(points=[[0,0],[1,0],[1,3],[2-overlapgap,3],[2-overlapgap,4],[0,4]]);
}


module rails_bottom() {
    // Front.
    translate([outside[0]-wfh,0,outside[2]/2-rail_sink_h])
    rotate([0,0,90])
        railseed(wph-wfh);

    // Rear.
    translate([wfh,outside[1],outside[2]/2-rail_sink_h])
    rotate([0,0,-90])
        railseed(wph-wfh);
}

module rails_top() {
    // Front.
    translate([wfh,wall+rail_engage_w,outside[2]/2-rail_sink_h])
    rotate([0,0,-90])
        railseed(wph-wfh);

    // Rear.
    translate([outside[0]-wfh,outside[1]-wall-rail_engage_w,outside[2]/2-rail_sink_h])
    rotate([0,0,90])
        railseed(wph-wfh);
}

module bump() {
    translate([0,outside[1]-bump_inset_y,-bump_r])
    rotate([90,0,0])
    linear_extrude(outside[1]-bump_inset_y*2)
        polygon([[bump_r,0],[bump_r*2,0],[bump_r*3,bump_r],[0,bump_r]]);
}

module bumps() {
    // Bottom.
    translate([bump_inset_x,0,0])
    bump();
    
    // Top.
    translate([bump_inset_x+bump_r*3,0,outside[2]])
    rotate([0,180,0])
        bump();
}

module bottom_box() {
    container();
    bumps();
    rails_bottom();
}

module top_box() {
    container();
    bumps();
    rails_top();
}

module full_box(model) {
    if (model) {
        // Bottom box.
        bottom_box();
        
        // Top box.
        translate([outside[0],0,outside[2]])
        translate([wfh+1,0,0])
        rotate([0,180,0])
            #top_box();
    } else {
        // Bottom box.
        rotate([0,-90,0])
            bottom_box();
        
        translate([bump_r*2+1, outside[1], 0])
        rotate([0,-90,180])
            top_box();
    }
}

full_box(!true);

