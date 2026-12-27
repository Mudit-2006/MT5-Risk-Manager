struct AccountView
{
   string currency;
   double equity,balance,floating,freeMargin,margin,credit;
   bool hedging;
   int decimals;
};
struct PositionLine
{
   string symbol;
   bool buy;
   double lots,profit,stop;
};
struct Exposure
{
   int count,unprotected,pending;
   double longUsed,shortUsed;
};
PositionLine positions[];

bool ReadAccount(AccountView &a)
{
   a.currency=AccountInfoString(ACCOUNT_CURRENCY);
   a.equity=AccountInfoDouble(ACCOUNT_EQUITY);
   a.balance=AccountInfoDouble(ACCOUNT_BALANCE);
   a.credit=AccountInfoDouble(ACCOUNT_CREDIT);
   a.floating=AccountInfoDouble(ACCOUNT_PROFIT);
   a.freeMargin=AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   a.margin=AccountInfoDouble(ACCOUNT_MARGIN);
   a.decimals=(int)AccountInfoInteger(ACCOUNT_CURRENCY_DIGITS);
   a.hedging=AccountInfoInteger(ACCOUNT_MARGIN_MODE)==ACCOUNT_MARGIN_MODE_RETAIL_HEDGING;
   return a.currency!="" && a.decimals>=0 && a.decimals<=8 &&
          MathIsValidNumber(a.equity) && MathIsValidNumber(a.balance) &&
          MathIsValidNumber(a.credit) && MathIsValidNumber(a.floating) &&
          MathIsValidNumber(a.freeMargin) && NonNegative(a.margin);
}

// Aggregate only the chart symbol's lots. Lots from unlike contracts cannot
// be added as cash exposure. Account-wide used margin is shown separately.
bool ReadExposure(Exposure &e)
{
   ZeroMemory(e);
   e.count=PositionsTotal();
   e.pending=OrdersTotal();
   if(e.count<0 || e.pending<0 || ArrayResize(positions,e.count,32)!=e.count) return false;
   for(int i=0;i<e.count;i++)
   {
      long side=0;
      if(PositionGetTicket(i)==0 || !PositionGetString(POSITION_SYMBOL,positions[i].symbol) ||
         !PositionGetInteger(POSITION_TYPE,side) ||
         !PositionGetDouble(POSITION_VOLUME,positions[i].lots) ||
         !PositionGetDouble(POSITION_PROFIT,positions[i].profit) ||
         !PositionGetDouble(POSITION_SL,positions[i].stop) || !Positive(positions[i].lots) ||
         !MathIsValidNumber(positions[i].profit) || !NonNegative(positions[i].stop)) return false;
      positions[i].buy=side==POSITION_TYPE_BUY;
      if(positions[i].stop==0) e.unprotected++;
      if(positions[i].symbol!=_Symbol) continue;
      if(positions[i].buy) e.longUsed+=positions[i].lots;
      else e.shortUsed+=positions[i].lots;
   }
   for(int i=0;i<e.pending;i++)
   {
      long side=0;
      string symbol;
      double lots;
      if(OrderGetTicket(i)==0 || !OrderGetString(ORDER_SYMBOL,symbol) ||
         !OrderGetInteger(ORDER_TYPE,side) || !OrderGetDouble(ORDER_VOLUME_CURRENT,lots) ||
         !NonNegative(lots)) return false;
      if(symbol!=_Symbol) continue;
      if(side==ORDER_TYPE_BUY_LIMIT || side==ORDER_TYPE_BUY_STOP ||
         side==ORDER_TYPE_BUY_STOP_LIMIT || side==ORDER_TYPE_BUY) e.longUsed+=lots;
      else if(side==ORDER_TYPE_SELL_LIMIT || side==ORDER_TYPE_SELL_STOP ||
              side==ORDER_TYPE_SELL_STOP_LIMIT || side==ORDER_TYPE_SELL) e.shortUsed+=lots;
   }
   return e.count==PositionsTotal() && e.pending==OrdersTotal();
}

AccountView account;
Exposure exposure;
Ledger ledger;
Watermark water;
MarketRow market[7];
PlanResult plan;
PlanStatus status=NoQuote;
bool online=false,haveHistory=false,haveExposure=false,haveDD=false,historyDirty=true;
datetime clockNow=0,scanned=0;
string accountKey="";
double currentDD=-1,lastBalance=0,lastCredit=0;

void ResetReadings()
{
   haveHistory=false; haveExposure=false; haveDD=false;
   historyDirty=true; online=false; status=NoQuote;
   scanned=0; currentDD=-1;
   for(int i=0;i<7;i++) market[i].fresh=false;
}
void SampleAccount(const bool force)
{
   clockNow=TimeTradeServer();
   datetime lastTick=TimeCurrent();
   if(clockNow>0 && lastTick>clockNow && lastTick-clockNow<=MaxQuoteAgeSeconds) clockNow=lastTick;
   if(clockNow<=0 || !TerminalInfoInteger(TERMINAL_CONNECTED) || !ReadAccount(account) ||
      accountKey=="" || StatePath()!=accountKey)
      { ResetReadings(); return; }
   online=true;
   bool changed=account.balance!=lastBalance || account.credit!=lastCredit;
   if(force || historyDirty || changed || scanned==0 || clockNow<scanned ||
      clockNow-scanned>=(haveHistory ? 300 : 5) || clockNow/86400!=scanned/86400)
   {
      haveHistory=ReadLedger(clockNow,ledger);
      scanned=clockNow; historyDirty=false;
      lastBalance=account.balance; lastCredit=account.credit;
   }
   if(AccountInfoDouble(ACCOUNT_BALANCE)!=lastBalance || AccountInfoDouble(ACCOUNT_CREDIT)!=lastCredit)
      { ResetReadings(); return; }
   haveDD=haveHistory && SyncWatermark(accountKey,ledger,account.equity,
                                        account.balance+account.credit,water);
   currentDD=haveDD ? DrawdownPct(water.high,account.equity) : -1;
   haveExposure=ReadExposure(exposure);
   SampleMarket(_Symbol,clockNow,market[0]);
   for(int i=0;i<ArraySize(watch);i++) SampleMarket(watch[i],clockNow,market[i+1]);
   status=NoQuote;
   if(!market[0].fresh) return;
   if(!haveExposure) { status=BrokerData; return; }
   status=CalculatePlan(draft,market[0].tick,draft.equity ? account.equity : account.balance,
                        account.freeMargin,draft.buy ? exposure.longUsed : exposure.shortUsed,plan);
}
