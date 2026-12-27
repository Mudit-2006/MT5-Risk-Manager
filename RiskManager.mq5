#property strict
#property version "1.00"
#property description "Read-only position sizing. Never places or modifies orders."
#include "RiskMath.mqh"

enum PlanSide { PlanBuy, PlanSell };
enum CapitalBase { UseEquity, UseBalance };
input PlanSide Side=PlanBuy;
input CapitalBase Basis=UseEquity;
input double RiskPercent=0.50;          // Risk budget (%) - demo example
input double StopPrice=0.0;             // Absolute stop price (required)
input double CostsPerLot=0.0;           // Extra round-trip costs per lot in account currency
input int MaxQuoteAgeSeconds=60;

void Block(const string reason)
{
   Comment("MT5 RISK MANAGER    /    ",_Symbol,"    /    PREVIEW ONLY\n\n",
           "No size available\n",reason);
}

void RefreshPlan()
{
   if(!Positive(StopPrice)) { Block("Press F7 and set StopPrice."); return; }
   if(!MathIsValidNumber(CostsPerLot) || CostsPerLot<0 || MaxQuoteAgeSeconds<1)
      { Block("Check costs and quote age inputs."); return; }
   if(!TerminalInfoInteger(TERMINAL_CONNECTED))
      { Block("Disconnected from broker."); return; }
   MqlTick q;
   if(!SymbolInfoTick(_Symbol,q) || q.time<=0 ||
      MathAbs((double)(TimeTradeServer()-q.time))>MaxQuoteAgeSeconds)
      { Block("Missing or stale quote. Check market hours and clock."); return; }
   bool buy=(Side==PlanBuy);
   double tick=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
   long level=0;
   if(!SymbolInfoInteger(_Symbol,SYMBOL_TRADE_STOPS_LEVEL,level) ||
      !ValidStop(buy,q.bid,q.ask,StopPrice,tick,level*_Point))
      { Block("Check price grid and stop distance. Buy below Bid, sell above Ask."); return; }
   double funds=AccountInfoDouble(Basis==UseEquity ? ACCOUNT_EQUITY : ACCOUNT_BALANCE);
   double cash=RiskBudget(funds,RiskPercent);
   if(!Positive(cash)) { Block("Check account funds and risk percentage (0 < risk <= 100)."); return; }
   double low=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN);
   double high=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX);
   double step=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP);
   double entry=buy ? q.ask : q.bid;
   ENUM_ORDER_TYPE sideType=buy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   double pnl=0;
   if(!Positive(low) || !OrderCalcProfit(sideType,_Symbol,low,entry,StopPrice,pnl) ||
      !Positive(-pnl))
      { Block("Cannot estimate loss. Check symbol and conversion quotes."); return; }
   double lots=SizeLots(cash,-pnl/low+CostsPerLot,low,high,step);
   if(!Positive(lots)) { Block("Minimum lot exceeds budget or volume settings are invalid."); return; }
   if(!OrderCalcProfit(sideType,_Symbol,lots,entry,StopPrice,pnl) || !Positive(-pnl))
      { Block("Unable to verify final estimate."); return; }
   double loss=-pnl+lots*CostsPerLot;
   if(!Positive(loss) || loss>cash) { Block("Estimate exceeds budget. Waiting for refresh."); return; }
   double margin=0;
   if(!OrderCalcMargin(sideType,_Symbol,lots,entry,margin) ||
      !MathIsValidNumber(margin) || margin<0 || margin>AccountInfoDouble(ACCOUNT_MARGIN_FREE))
      { Block("Margin unavailable or estimated margin exceeds free margin."); return; }
   string currency=" "+AccountInfoString(ACCOUNT_CURRENCY);
   Comment("MT5 RISK MANAGER    /    ",_Symbol,buy ? "    BUY" : "    SELL",
           "\nQuote    ",TimeToString(q.time,TIME_DATE|TIME_SECONDS),
           "\nEntry    ",DoubleToString(entry,_Digits),"    Stop    ",DoubleToString(StopPrice,_Digits),
           "\n",Basis==UseEquity ? "Equity    " : "Balance    ",DoubleToString(funds,2),currency,
           "\nBudget    ",DoubleToString(cash,2),currency,
           "\n\nSIZE    ",DoubleToString(lots,8)," lots",
           "\nEstimated loss    ",DoubleToString(loss,2),currency,
           "\nEstimated margin    ",DoubleToString(margin,2),currency,
           "\n\nPreview only. No orders or stops placed. Actual losses can be higher.");
}

int OnInit()
{
   if(!EventSetTimer(1)) return INIT_FAILED;
   RefreshPlan();
   return INIT_SUCCEEDED;
}
void OnTimer() { RefreshPlan(); }
void OnDeinit(const int reason) { EventKillTimer(); Comment(""); }
