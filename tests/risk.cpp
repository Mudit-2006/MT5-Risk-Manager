// Adapt MQL numeric functions for desktop tests. No broker or terminal emulation.
#include <cmath>
#include <algorithm>
#include <cassert>
#include <iostream>
#define MathIsValidNumber std::isfinite
#define MathAbs std::abs
#define MathRound std::round
#define MathMin std::min
#define MathMax std::max
#define MathFloor std::floor
double NormalizeDouble(double v,int digits){
    double scale=std::pow(10.,digits);
    return std::round(v*scale)/scale;
}
#include "../RiskMath.mqh"
int main(){
    assert(RiskBudget(10000,0.5)==50);
    assert(RiskBudget(0,1)==0);
    assert(RiskBudget(100,101)==0);
    assert(RiskBudget(100,NAN)==0);
    assert(ValidStop(true,2399.8,2400,2395,.01,.5));
    assert(ValidStop(false,2399.8,2400,2405,.01,.5));
    assert(!ValidStop(true,2399.8,2400,2399.9,.01,0));
    assert(!ValidStop(false,2399.8,2400,2400.1,.01,.5));
    assert(!ValidStop(true,2399.8,2400,2395.005,.01,0));
    assert(SizeLots(50,500,.01,100,.01)==.10);
    assert(SizeLots(50,507,.01,100,.01)==.09);
    assert(SizeLots(4,500,.01,100,.01)==0);
    assert(SizeLots(500,10,.01,2,.01)==2);
    assert(SizeLots(78,100,.25,5,.25)==.75);
    assert(SizeLots(10,100,.01,1,0)==0);
    assert(SizeLots(10,0,.01,1,.01)==0);
    assert(DrawdownPct(1000,900)==10);
    assert(DrawdownPct(1000,1100)==0);
    assert(DrawdownPct(0,100)==-1);
    assert(ValidTarget(true,100,101,.1));
    assert(ValidTarget(false,100,99,.1));
    assert(!ValidTarget(true,100,99,.1));
    assert(!ValidTarget(false,100,99.12,.1));
    assert(NetRewardR(110,10,50)==2);
    assert(NetRewardR(5,10,50)==-.1);
    assert(AtLimit(5,5));
    assert(!AtLimit(5,0));
    assert(!AtLimit(4,5));
    int checks=0;
    for(double step : {.001,.01,.1,.25,1.0})
      for(int i=1;i<=10000;++i){
        double cash=i*.07, cost=1+(i%811)*.31;
        double v=SizeLots(cash,cost,step,10,step);
        assert(v>=0 && v<=10 && v*cost<=cash);
        assert(std::abs(v/step-std::round(v/step))<1e-7);
        assert(v+step>10 || (v+step)*cost>=cash-1e-8);
        ++checks;
      }
    std::cout<<"Passed 28 examples and "<<checks<<" sizing scenarios\n";
}
