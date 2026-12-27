#ifndef RISK_MATH_MQH
#define RISK_MATH_MQH
// Shared by MetaTrader and the portable test runner. No broker calls.
bool Positive(const double x) { return MathIsValidNumber(x) && x>0; }
bool NonNegative(const double x) { return MathIsValidNumber(x) && x>=0; }

double RiskBudget(const double funds,const double percent)
{
   if(!Positive(funds) || !Positive(percent) || percent>100) return 0;
   double cash=funds*(percent/100.0);
   return Positive(cash) ? cash : 0;
}

bool OnGrid(const double value,const double tick)
{
   if(!Positive(value) || !Positive(tick)) return false;
   double units=value/tick;
   return Positive(units) && units<=1e12 && MathAbs(units-MathRound(units))<=1e-6;
}

bool ValidStop(const bool buy,const double bid,const double ask,
               const double stop,const double tick,const double minimumGap)
{
   if(!Positive(bid) || !Positive(ask) || ask<bid || !OnGrid(stop,tick) ||
      !NonNegative(minimumGap)) return false;
   double gap=buy ? bid-stop : stop-ask;
   return gap>0 && gap+tick*1e-7>=minimumGap;
}

bool ValidTarget(const bool buy,const double entry,const double target,const double tick)
{
   return Positive(entry) && OnGrid(target,tick) && (buy ? target>entry : target<entry);
}

bool TargetAllowed(const bool buy,const double bid,const double ask,
                   const double target,const double tick,const double gap)
{
   return ValidTarget(buy,buy ? ask : bid,target,tick) && NonNegative(gap) &&
          (buy ? target-bid : ask-target)+tick*1e-7>=gap;
}

double SizeLots(const double cash,const double unitLoss,const double low,
                const double high,const double step)
{
   if(!Positive(cash) || !Positive(unitLoss) || !Positive(low) ||
      !Positive(high) || high<low || !Positive(step)) return 0;
   double cap=MathMin(high,cash/unitLoss);
   double count=MathFloor((cap-low)/step+1e-9);
   if(!NonNegative(count) || count>1e12) return 0;
   double lots=NormalizeDouble(low+count*step,8);
   if(lots>high || lots*unitLoss>cash)
      lots=NormalizeDouble(low+(count-1)*step,8);
   if(!Positive(lots) || lots<low || lots>high || lots*unitLoss>cash ||
      MathAbs((lots-low)/step-MathRound((lots-low)/step))>1e-6) return 0;
   return lots;
}

double NetRewardR(const double gross,const double costs,const double loss)
{
   if(!Positive(loss) || !Positive(gross) || !NonNegative(costs)) return -1;
   return (gross-costs)/loss;
}

double DrawdownPct(const double highWater,const double equity)
{
   if(!Positive(highWater) || !MathIsValidNumber(equity)) return -1;
   return equity>=highWater ? 0 : 100.0*(highWater-equity)/highWater;
}

bool AtLimit(const double value,const double limit)
{
   return Positive(limit) && MathIsValidNumber(value) && value>=limit;
}

// Unknown data must neither notify nor re-arm an already active warning.
bool ThresholdCrossed(const bool known,const double value,const double threshold,bool &active)
{
   if(!known) return false;
   bool before=active;
   active=AtLimit(value,threshold);
   return active && !before;
}
#endif
