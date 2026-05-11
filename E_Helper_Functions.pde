//A set of general motion functions used by every motile object.

PVector bounce(PVector pos, PVector vel) { //causes the object to bounce while hitting the edges of the program's window
  if(pos.x > width|| pos.x < 0) {
    vel.x *= -1;}
  if(pos.y > height|| pos.y < 0) {
    vel.y *= -1;}
  return vel;  
}//close bounce() function
     
PVector headTowards(PVector thispos, PVector targetpos, int speed) {//directs the object to a target position
  PVector newDirection = new PVector();
  PVector displacement = PVector.sub(targetpos, thispos);
  float angle = displacement.heading();
  newDirection.x = speed*cos(angle);
  newDirection.y = speed*sin(angle);
  return newDirection;
}//close headTowards() function
     
PVector changedirection(int speed) {//directs the object in a random angle
  float angle = random(0, TWO_PI);
  PVector unitVec = new PVector(cos(angle), sin(angle));
  unitVec.mult(speed);
  return unitVec;
}//close changedirection() function
