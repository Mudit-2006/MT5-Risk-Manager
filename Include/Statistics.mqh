// Windows use server calendar boundaries. Exit statistics and booked
// cash totals are intentionally separate (entry fees affect cash immediately).
enum ReportWindow { DayWindow, WeekWindow, MonthWindow, AllWindow };
struct Performance
{
   double net,winsCash,lossesCash;
   int exits,wins,losses,streak;
};
struct Ledger
{
   Performance period[4];
   datetime day,week,month;
   double flow;
   ulong first;
   int count;
};
void RecordDeal(Performance &s,const double net,const bool closing)
{
   s.net+=net;
   if(!closing) return;
   s.exits++;
   if(net>0) { s.wins++; s.winsCash+=net; }
   if(net<0) { s.losses++; s.lossesCash-=net; s.streak++; }
   else s.streak=0;
}
double WinRate(const Performance &s) { return s.exits>0 ? 100.0*s.wins/s.exits : -1; }
double ProfitFactor(const Performance &s) { return s.lossesCash>0 ? s.winsCash/s.lossesCash : -1; }
double MeanWin(const Performance &s) { return s.wins>0 ? s.winsCash/s.wins : 0; }
double MeanLoss(const Performance &s) { return s.losses>0 ? s.lossesCash/s.losses : 0; }
double Payoff(const Performance &s)
{
   return s.wins>0 && s.losses>0 ? MeanWin(s)/MeanLoss(s) : -1;
}
bool CalendarStart(const datetime stamp,Ledger &book)
{
   MqlDateTime d;
   if(!TimeToStruct(stamp,d)) return false;
   book.day=stamp-(d.hour*3600+d.min*60+d.sec);
   book.week=book.day-((d.day_of_week+6)%7)*86400;
   book.month=book.day-(d.day-1)*86400;
   return true;
}

bool AddDeal(Ledger &book,const datetime when,const long kind,const long entry,
             const double profit,const double commission,const double swap,const double fee)
{
   double net=profit+commission+swap+fee;
   if(!MathIsValidNumber(net)) return false;
   if(kind==DEAL_TYPE_BALANCE || kind==DEAL_TYPE_CREDIT || kind==DEAL_TYPE_BONUS)
   {
      book.flow+=net;
      return MathIsValidNumber(book.flow);
   }
   bool trade=kind==DEAL_TYPE_BUY || kind==DEAL_TYPE_SELL;
   bool charge=kind==DEAL_TYPE_COMMISSION || kind==DEAL_TYPE_COMMISSION_DAILY ||
               kind==DEAL_TYPE_COMMISSION_MONTHLY || kind==DEAL_TYPE_CHARGE;
   if(!trade && !charge) return true;
   bool closing=trade && (entry==DEAL_ENTRY_OUT || entry==DEAL_ENTRY_OUT_BY || entry==DEAL_ENTRY_INOUT);
   RecordDeal(book.period[AllWindow],net,closing);
   if(when>=book.month) RecordDeal(book.period[MonthWindow],net,closing);
   if(when>=book.week) RecordDeal(book.period[WeekWindow],net,closing);
   if(when>=book.day) RecordDeal(book.period[DayWindow],net,closing);
   return true;
}

// Refresh only on invalidation, account changes, rollover or periodic reconciliation.
bool ReadLedger(const datetime stamp,Ledger &book)
{
   ZeroMemory(book);
   // A terminal-estimated clock can lag the latest server-stamped deal.
   if(!CalendarStart(stamp,book) || !HistorySelect(0,stamp+86400)) return false;
   book.count=HistoryDealsTotal();
   if(book.count<=0) return false; // Empty history cannot establish the funding baseline.
   long previous=0;
   for(int i=0;i<book.count;i++)
   {
      ulong ticket=HistoryDealGetTicket(i);
      long kind,entry,when;
      double profit,commission,swap,fee;
      if(ticket==0 || !HistoryDealGetInteger(ticket,DEAL_TYPE,kind) ||
         !HistoryDealGetInteger(ticket,DEAL_ENTRY,entry) ||
         !HistoryDealGetInteger(ticket,DEAL_TIME,when) || when<previous || when<=0 ||
         when>=book.day+86400 ||
         !HistoryDealGetDouble(ticket,DEAL_PROFIT,profit) ||
         !HistoryDealGetDouble(ticket,DEAL_COMMISSION,commission) ||
         !HistoryDealGetDouble(ticket,DEAL_SWAP,swap) ||
         !HistoryDealGetDouble(ticket,DEAL_FEE,fee)) return false;
      if(i==0) book.first=ticket;
      previous=when;
      if(!AddDeal(book,(datetime)when,kind,entry,profit,commission,swap,fee)) return false;
   }
   for(int k=0;k<4;k++)
      if(!MathIsValidNumber(book.period[k].net) || !MathIsValidNumber(book.period[k].winsCash) ||
         !MathIsValidNumber(book.period[k].lossesCash)) return false;
   return true;
}
