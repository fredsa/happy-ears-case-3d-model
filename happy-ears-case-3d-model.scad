//$fn=5;

delta=0.01;

cavity=[15,32,10];
wall=2;
outside=cavity+2*[wall,wall,wall];
corner_r=2;

wall_h_bottom=outside[2]-wall-1;
wall_h_top=wall+1;

// Width of full height section.
wfh=4;

// Width of parital height section.
wph=outside[0]-wfh;

// Material to remove for adjacent interlocking geometry.
overlapgap=.03;

rail_h=5;
rail_engage_h=1.5;
rail_sink_h=rail_h-rail_engage_h;
rail_engage_w=1;

bump_r=1;
bump_h=.5;
bump_w=1.5;
bump_inset_x=1;
bump_inset_l=3;

module container(wall_h, top) {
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
        translate([wfh,-delta,wall_h-rail_h+rail_sink_h-delta])
            cube(outside+[0,2*delta,2*delta]);

        if (top) {
            // Remove second top portion of the box.
            translate([-delta,-delta,wall_h+rail_h-rail_sink_h-delta])
                cube(outside+[2*delta,2*delta,2*delta]);

            // Remove right portion of the box.
            translate([outside[0]-wfh,-delta,-delta])
                cube(outside+[0,2*delta,2*delta]);
        }
  }
}

module railseed(length) {
    translate([0,length,0])
    rotate([90, 0, 0])
    linear_extrude(length)
        //   __
        //  |  \
        //  |  /
        //  |  \
        //  |   |
        //  |   |
        //  +---+
        polygon(points=[
            [0,0.5], [2-overlapgap,0.5],
            [2-overlapgap,2],
            [1-overlapgap,3], [2-overlapgap,4],
            [1-overlapgap,5], [0,5]
        ]);
}


module rails_bottom() {
    // Front.
    translate([outside[0]-wfh,0,wall_h_bottom-rail_sink_h])
    rotate([0,0,90])
        railseed(wph-wfh);

    // Rear.
    translate([wfh,outside[1],wall_h_bottom-rail_sink_h])
    rotate([0,0,-90])
        railseed(wph-wfh);
}

module rails_top() {
    // Front.
    translate([wfh,wall+rail_engage_w,wall_h_top-rail_sink_h])
    rotate([0,0,-90])
        union() {
            railseed(wph-wfh);
            // Close out rail for printing.
            translate([0,wall-wfh,3])
                cube([wall,wfh-wall,2-overlapgap]);
        }

    
    // Rear.
    translate([outside[0]-wfh,outside[1]-wall-rail_engage_w,wall_h_top-rail_sink_h])
    rotate([0,0,90])
        union() {
            railseed(wph-wfh);
            // Close out rail for printing.
            translate([0,wph-wfh,3])
                cube([wall,wfh-wall,2-overlapgap]);
        }
}

module bump(length) {
    translate([0,length+bump_inset_l,-bump_r])
    rotate([90,0,0])
    linear_extrude(length)
        polygon([[bump_r,0],[bump_r*2,0],[bump_r*3,bump_r],[0,bump_r]]);
}

module bumps_bottom() {
    l=outside[2]-bump_inset_l*2;

    // Front bumps.
    translate([bump_w+2*bump_r+3*bump_inset_x,0,-.5])
    rotate([90,0,180])
        bump(l);

    translate([2*bump_w+4*bump_r+4*bump_inset_x,0,-.5])
    rotate([90,0,180])
        bump(l);
    
    // Back bumps.
    translate([bump_r/2+3*bump_inset_x,outside[1],-.5])
    rotate([90,0,0])
        bump(l);

    translate([bump_r/2+bump_w+2*bump_r+4*bump_inset_x,outside[1],-.5])
    rotate([90,0,0])
        bump(l);
}

module bumps_top() {
    l=outside[1]-bump_inset_l*2;
    
    // Bottom bumps.
    translate([outside[0]-wfh-bump_w-2*bump_r-2,0,0])
        bump(l);
    translate([outside[0]-wfh-2*bump_w-4*bump_r-bump_inset_x-2,0,0])
        bump(l);
}

module bottom_box() {
    container(wall_h_bottom, top=false);
    bumps_bottom();
    rails_bottom();
}

module top_box() {
    container(wall_h_top, top=true);
    bumps_top();
    rails_top();
}

module full_box(print) {
    if (print) {
        // Bottom box.
        bottom_box();
        
        translate([-1, 0, 0])
        translate([-bump_r*2, 0, 0])
        rotate([0,-90,0])
            top_box();
    } else {
        // Bottom box.
        bottom_box();
        
        // Top box.
        translate([15,0,0])
        translate([outside[0],0,outside[2]])
        rotate([0,180,0])
            top_box();
    }
}

full_box(true);

