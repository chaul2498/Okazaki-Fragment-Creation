// -----------------------------------------------------------
// ICS4UI - Object Oriented Programming (OOP) Design Project
// RNA Primer Creation - Leah Chau
//
// A program which illustrates a simplified model of DNA
// replication to highlight the differences between the creation
// of RNA primers on the leading and lagging halves of a 
// replication bubble, and why Okazaki Fragements occur.
// -----------------------------------------------------------


//Parameters:

//Enzyme Quantity
int qtHelicase = 2; //the amount of helicase enzymes availble
int qtPrimase = 10; //the amount of RNA primase enzymes availble

//Strand Details
int qtStrands = 3; //the quantity of DNA strands to be replicated
int strandLength = 60; //the quantity of nucleotides per DNA strand. !! IF SET TOO LARGE, THE STRAND WILL PROCEED OFF-SCREEN !!
int strandDist = 50; //the distance between DNA strands. !! IF SET TOO LARGE WITH TOO MANY STRANDS, SOME MIGHT FALL OFF-SCREEEN !! Strand Distance must be a miniumum of 50 to allow for labels.

//Display Options
boolean keepDrawing = true; //when set to true, enzymes will be drawn moving around while idle (not currently performing a function).
boolean label = true; //when set to true, labels the strands, their direction, and the location of the replication origin.
boolean legend = true; //when set to true, displays a legend describing each object

//Legend Positional Information

int upperx, uppery, lowerx, lowery; //the upper and lower corners of the legend's box

int picturex, textx; //the x-coords. of the picture are text columns

int enzymey, ay, ty, cy, gy; // the y-coords. for the legend's representation of the enzymes and nucleotides
int ety, aty, tty, cty, gty; //the y-coords. the the legend's text

//Arrays and Array Lists:
Strand[] strands; 
Helicase[] helicases;
Primase [] primases;

ArrayList<Nucleotide> freetobond = new ArrayList();

ArrayList<Nucleotide> adenine = new ArrayList();
ArrayList<Nucleotide> guanine = new ArrayList();
ArrayList<Nucleotide> cytosine = new ArrayList();
ArrayList<Nucleotide> thymine = new ArrayList();

ArrayList<Nucleotide> usedNucleotides = new ArrayList();




void setup() {
 
 size(900,500); //creating the window
 background(0);
 
 strands = new Strand[qtStrands]; //creating the arrays for the strands and enzymes
 helicases = new Helicase[qtHelicase];
 primases = new Primase[qtPrimase];
 
 
 for(int i = 0; i < qtPrimase; i++) { //generates 20 of each nitrogenous-base variation to free-float around
 float x = random(0,width);
 float y = random(0,height);
 adenine.add(new Nucleotide("A", x, y, 1));
 guanine.add(new Nucleotide("G", x, y, 1));
 cytosine.add(new Nucleotide("C", x, y, 1));
 thymine.add(new Nucleotide("T", x, y, 1));
 }
 
 strandDist += 80;
 
 for(int i = 0; i < qtStrands; i++) { //generates each strand
   strands[i] = new Strand(strandLength, (45 + strandDist * i));
 }
 
 for(int i = 0; i < qtHelicase; i++) { //generates each helicase
   helicases[i] = new Helicase(10,10,2);
 }
 
 for(int i = 0; i < qtPrimase; i++) { //generates each RNA primase
   primases[i] = new Primase(10,10,2);
 }
 
 if(legend) { //if enabled, sets the positions for elements of the legend
   lowerx = width - 10; lowery = height - 10;
   upperx = width - 200; uppery = height - 100;
   
   picturex = width - 190; textx = picturex + 10;
   
   enzymey = height - 90; ay = height - 65; ty = height - 50; cy = height - 35; gy = height - 20;
   ety = enzymey + 3; aty = ay + 3; tty = ty + 3; cty = cy + 3; gty = gy + 3;
 } //close legend-coordinate-making
 
}//close setup()

void draw() {
  textAlign(CENTER);
  rectMode(CORNER);
  background(0);
  
 for(int i = 0; i < adenine.size(); i++) {
   adenine.get(i).drawMe();
   adenine.get(i).move();
 }
 
 for(int i = 0; i < thymine.size(); i++) {
   thymine.get(i).drawMe();
   thymine.get(i).move();
 }
 
 for(int i = 0; i < guanine.size(); i++) {
   guanine.get(i).drawMe();
   guanine.get(i).move();
 }
 
 for(int i = 0; i < cytosine.size(); i++) {
   cytosine.get(i).drawMe();
   cytosine.get(i).move();
 }

  for(int i = 0; i < qtStrands; i++) {
   strands[i].drawMe();
 }

  for(int i = 0; i < qtHelicase; i++) {
   if(helicases[i].activity != HBehaviour.Idle || keepDrawing ) {
   helicases[i].drawMe();}
   helicases[i].move();
 }
 
  for(int i = 0; i < qtPrimase; i++) {
   if(primases[i].activity != RBehaviour.Idle || keepDrawing) {
   primases[i].drawMe();}
   primases[i].move();
 }
 
 if(legend) {//if enabled, draws the legend
   textAlign(LEFT);
   rectMode(CORNERS);
   fill(255);
   rect(upperx, uppery, lowerx, lowery);
   fill(100);
   circle(picturex, enzymey, 10);
   fill(255, 128, 189);
   circle(picturex, ay, 10);
   fill(175, 245, 144);
   circle(picturex, ty, 10);
   fill(245, 225, 144);
   circle(picturex, cy, 10);
   fill(148, 187, 255);
   circle(picturex, gy, 10);
   
   fill(0);
   text("enzymes - helicase / RNA primase", textx, ety);
   text("adenine", textx, aty);
   text("thymine / uracil", textx, tty);
   text("cytosine", textx, cty);
   text("guanine", textx, gty);
 }//close legend-drawing
 
}//close draw()
