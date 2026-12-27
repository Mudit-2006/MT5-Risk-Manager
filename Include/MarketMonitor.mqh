struct MarketRow
{
   string symbol;
   bool fresh;
   double bid,ask,points;
   int digits;
   int session; // -1 no schedule, 0 outside, 1 inside
   MqlTick tick;
};

bool FreshTick(const MqlTick &q,const double point,const datetime stamp,const int maxAge)
{
   return maxAge>0 && stamp>0 && q.time>0 && Positive(point) && Positive(q.bid) &&
          Positive(q.ask) && q.ask>=q.bid && MathAbs((double)(stamp-q.time))<=maxAge;
}
bool InSession(const int start,const int finish,const int seconds,const bool previous)
{
   int endSecond=finish;
   if(endSecond<=start) endSecond+=86400;
   int current=seconds+(previous ? 86400 : 0);
   return current>=start && current<endSecond;
}
int SessionState(const string symbol,const datetime stamp)
{
   MqlDateTime d;
   if(!TimeToStruct(stamp,d)) return -1;
   int seconds=d.hour*3600+d.min*60+d.sec;
   bool known=false;
   for(int back=0;back<2;back++)
   {
      ENUM_DAY_OF_WEEK weekday=(ENUM_DAY_OF_WEEK)((d.day_of_week+7-back)%7);
      datetime start,finish;
      for(uint j=0;j<32;j++)
      {
         if(!SymbolInfoSessionTrade(symbol,weekday,j,start,finish)) break;
         known=true;
         if(InSession((int)(start%86400),(int)(finish%86400),seconds,back==1)) return 1;
      }
   }
   if(!known)
   {
      datetime begin,end;
      for(int i=0;i<7;i++)
         if(SymbolInfoSessionTrade(symbol,(ENUM_DAY_OF_WEEK)i,0,begin,end)) return 0;
      return -1;
   }
   return 0;
}
void SampleMarket(const string symbol,const datetime stamp,MarketRow &m)
{
   m.symbol=symbol;
   m.fresh=false; m.points=-1; m.session=-1;
   long digits=0;
   if(!SymbolInfoInteger(symbol,SYMBOL_DIGITS,digits) || digits<0 || digits>8) return;
   m.digits=(int)digits;
   m.session=SessionState(symbol,stamp);
   double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
   if(!SymbolInfoTick(symbol,m.tick) || !FreshTick(m.tick,point,stamp,MaxQuoteAgeSeconds)) return;
   m.bid=m.tick.bid; m.ask=m.tick.ask;
   m.points=NormalizeDouble((m.ask-m.bid)/point,6);
   m.fresh=NonNegative(m.points);
}
