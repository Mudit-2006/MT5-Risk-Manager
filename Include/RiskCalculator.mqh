enum PlanStatus
{
   SizeOK, NoQuote, InvalidStop, InvalidTP, InvalidRisk, BrokerData,
   TooSmall, OverBudget, MarginFailed, Restricted
};
struct PlanResult
{
   double entry,budget,lots,loss,margin,target,reward,multiple;
};

// Solve in account currency. Start with a linear approximation, round
// outwards on the tick grid and reprice with the server's profit model.
bool PriceForR(const PlanInputs &p,const ENUM_ORDER_TYPE sideType,const double tick,
               const double gap,const MqlTick &q,const double grossLoss,PlanResult &r)
{
   double needed=p.ratio*r.loss+r.lots*p.cost;
   // Keep the original stop P/L. Subtracting a large commission back out
   // of a rounded total can make a small, valid loss appear to be zero.
   if(!Positive(grossLoss) || !Positive(needed)) return false;
   double distance=MathAbs(r.entry-p.stop)*(needed/grossLoss);
   distance=MathMax(tick,MathMax(distance,gap-(q.ask-q.bid)));
   if(!Positive(distance)) return false;
   for(int i=0;i<12;i++)
   {
      double units=(p.buy ? r.entry+distance : r.entry-distance)/tick;
      if(!Positive(units) || units>1e12) return false;
      r.target=NormalizeDouble((p.buy ? MathCeil(units-1e-8) : MathFloor(units+1e-8))*tick,_Digits);
      if(!TargetAllowed(p.buy,q.bid,q.ask,r.target,tick,gap)) return false;
      double gross=0;
      if(!OrderCalcProfit(sideType,_Symbol,r.lots,r.entry,r.target,gross) || !Positive(gross)) return false;
      double actual=MathAbs(r.target-r.entry);
      double next=MathMax(gap-(q.ask-q.bid),actual*needed/gross);
      if(gross+1e-10>=needed && actual-next<tick+1e-9*tick) return true;
      distance=gross<needed ? MathMax(actual+tick,next) : next;
      if(!Positive(distance)) return false;
   }
   return false;
}

// Returns a value only after verifying the actual volume, loss and margin.
// The caller discards every field on failure.
PlanStatus CalculatePlan(const PlanInputs &p,const MqlTick &q,const double funds,
                         const double freeMargin,const double committed,PlanResult &r)
{
   r.entry=p.buy ? q.ask : q.bid;
   long stops=0,mode=0,flags=0;
   double tick=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   double point=SymbolInfoDouble(_Symbol,SYMBOL_POINT);
   double limit=0;
   if(!Positive(point) || !Positive(tick) || !NonNegative(committed) ||
      !SymbolInfoInteger(_Symbol,SYMBOL_TRADE_STOPS_LEVEL,stops) || stops<0 ||
      !SymbolInfoInteger(_Symbol,SYMBOL_TRADE_MODE,mode) ||
      !SymbolInfoInteger(_Symbol,SYMBOL_ORDER_MODE,flags) ||
      !SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_LIMIT,limit) || !NonNegative(limit)) return BrokerData;
   if((mode!=SYMBOL_TRADE_MODE_FULL &&
       mode!=(p.buy ? SYMBOL_TRADE_MODE_LONGONLY : SYMBOL_TRADE_MODE_SHORTONLY)) ||
      (flags & SYMBOL_ORDER_MARKET)==0 || (flags & SYMBOL_ORDER_SL)==0) return Restricted;
   double gap=point*stops;
   if(!ValidStop(p.buy,q.bid,q.ask,p.stop,tick,gap)) return InvalidStop;
   if(!NonNegative(p.target) || !NonNegative(p.ratio) ||
      (p.target>0 && !TargetAllowed(p.buy,q.bid,q.ask,p.target,tick,gap))) return InvalidTP;
   if((p.target>0 || p.ratio>0) && (flags & SYMBOL_ORDER_TP)==0) return Restricted;
   r.budget=p.percent ? RiskBudget(funds,p.amount) : p.amount;
   if(!Positive(funds) || !Positive(r.budget) || r.budget>funds || !NonNegative(p.cost)) return InvalidRisk;
   double low=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double high=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX);
   double step=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   if(!Positive(low) || !Positive(high) || !Positive(step)) return BrokerData;
   if(limit>0) high=MathMin(high,NormalizeDouble(limit-committed,8));
   ENUM_ORDER_TYPE sideType=p.buy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   double pnl=0;
   if(!OrderCalcProfit(sideType,_Symbol,low,r.entry,p.stop,pnl) || !Positive(-pnl)) return BrokerData;
   r.lots=SizeLots(r.budget,-pnl/low+p.cost,low,high,step);
   if(!Positive(r.lots)) return TooSmall;
   if(!OrderCalcProfit(sideType,_Symbol,r.lots,r.entry,p.stop,pnl) || !Positive(-pnl)) return BrokerData;
   double costs=r.lots*p.cost;
   r.loss=-pnl+costs;
   if(!Positive(r.loss) || r.loss>r.budget) return OverBudget;
   if(!OrderCalcMargin(sideType,_Symbol,r.lots,r.entry,r.margin) ||
      !NonNegative(r.margin) || !NonNegative(freeMargin) || r.margin>freeMargin) return MarginFailed;
   r.target=p.target;
   r.reward=0; r.multiple=0;
   if(p.target==0 && p.ratio>0 && !PriceForR(p,sideType,tick,gap,q,-pnl,r)) return InvalidTP;
   if(r.target>0)
   {
      double gross=0;
      if(!OrderCalcProfit(sideType,_Symbol,r.lots,r.entry,r.target,gross) || !Positive(gross)) return BrokerData;
      r.reward=gross-costs;
      r.multiple=NetRewardR(gross,costs,r.loss);
      if(!MathIsValidNumber(r.multiple) || (p.target==0 && r.multiple+1e-9<p.ratio)) return InvalidTP;
   }
   return SizeOK;
}
