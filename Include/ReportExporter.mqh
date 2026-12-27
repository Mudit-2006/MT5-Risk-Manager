// Four aggregate rows. Account identifiers, tickets and strategy comments
// never leave the terminal. Reject CSV metacharacters in broker-provided text.
bool SafeText(const string text)
{
   return StringFind(text,",")<0 && StringFind(text,"\"")<0 &&
          StringFind(text,"\r")<0 && StringFind(text,"\n")<0;
}
string Metric(const bool valid,const double value,const int decimals)
{
   return valid ? F(value,decimals) : "NA";
}
bool WriteReport(const int h)
{
   if(FileWrite(h,"broker_time","window","currency","balance","equity","floating_pl","booked_net",
                "peak_adjusted","dd_pct","max_dd_pct","symbol","spread_points","positions",
                "missing_sl","margin_used","exit_deals","wins","losses","win_rate_pct",
                "profit_factor","avg_win","avg_loss","payoff","ending_loss_streak")==0) return false;
   string windows[4]={"day","week","month","all"};
   int decimals=account.decimals;
   for(int i=0;i<4;i++)
   {
      Performance s=ledger.period[i];
      if(FileWrite(h,TimeToString(clockNow,TIME_DATE|TIME_SECONDS),windows[i],"ccy:"+account.currency,
           F(account.balance,decimals),F(account.equity,decimals),F(account.floating,decimals),
           F(s.net,decimals),Metric(haveDD,water.high,decimals),Metric(haveDD,currentDD,4),
           Metric(haveDD,water.worst,4),"symbol:"+_Symbol,Metric(market[0].fresh,market[0].points,6),
           Metric(haveExposure,exposure.count,0),Metric(haveExposure,exposure.unprotected,0),
           F(account.margin,decimals),s.exits,s.wins,s.losses,Metric(s.exits>0,WinRate(s),4),
           Metric(s.losses>0,ProfitFactor(s),4),Metric(s.wins>0,MeanWin(s),decimals),
           Metric(s.losses>0,-MeanLoss(s),decimals),Metric(Payoff(s)>=0,Payoff(s),4),s.streak)==0)
         return false;
   }
   return true;
}
bool ExportReport()
{
   if(!online || !haveHistory || !SafeText(_Symbol) || !SafeText(account.currency)) return false;
   string name="RiskReport_"+IntegerToString((long)clockNow)+"_"+IntegerToString((long)GetMicrosecondCount())+".csv";
   if(FileIsExist(name)) return false;
   int h=FileOpen(name,FILE_READ|FILE_WRITE|FILE_CSV|FILE_ANSI,',',CP_UTF8);
   if(h==INVALID_HANDLE) return false;
   if(FileSize(h)>0) { FileClose(h); return false; }
   bool ok=WriteReport(h);
   FileFlush(h);
   FileClose(h);
   if(!ok) FileDelete(name);
   return ok;
}
