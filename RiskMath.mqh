#ifndef RISK_MATH_MQH
#define RISK_MATH_MQH
// Pure functions shared with the portable C++ test runner.
bool Positive(const double x)
{
   return MathIsValidNumber(x) && x>0;
}

double RiskBudget(const double funds,const double percent)
{
   if(!Positive(funds) || !Positive(percent) || percent>100) return 0;
   double cash=funds*(percent/100.0);
   return Positive(cash) ? cash : 0;
}

bool ValidStop(const bool buy,const double bid,const double ask,
               const double stop,const double tick,const double minimumGap)
{
   if(!Positive(bid) || !Positive(ask) || ask<bid || !Positive(stop) ||
      !Positive(tick) || !MathIsValidNumber(minimumGap) || minimumGap<0) return false;
   double units=stop/tick;
   if(!Positive(units) || MathAbs(units-MathRound(units))>1e-6) return false;
   double gap=buy ? bid-stop : stop-ask;
   return gap>0 && gap+tick*1e-7>=minimumGap;
}

double SizeLots(const double cash,const double unitLoss,const double low,
                const double high,const double step)
{
   if(!Positive(cash) || !Positive(unitLoss) || !Positive(low) ||
      !Positive(high) || high<low || !Positive(step)) return 0;
   double cap=MathMin(high,cash/unitLoss);
   if(cap<low && low*unitLoss>cash) return 0;
   double count=MathFloor((cap-low)/step+1e-9);
   if(!MathIsValidNumber(count) || count<0 || count>1e12) return 0;
   double lots=NormalizeDouble(low+count*step,8);
   if(lots>high || lots*unitLoss>cash)
      lots=NormalizeDouble(low+(count-1)*step,8);
   if(!Positive(lots) || lots<low || lots>high || lots*unitLoss>cash) return 0;
   return lots;
}
#endif
