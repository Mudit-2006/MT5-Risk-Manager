bool alertActive[6],alertKnown[6];
double readings[6],limits[6];
datetime lastWindow[3];
void ResetAlerts()
{
   ArrayInitialize(alertActive,false);
   ArrayInitialize(alertKnown,false);
   ArrayInitialize(lastWindow,0);
   limits[0]=DailyLossCash; limits[1]=WeeklyLossCash; limits[2]=MonthlyLossCash;
   limits[3]=DrawdownLimitPct; limits[4]=SpreadLimitPoints; limits[5]=LossStreakLimit;
}
int EvaluateAlerts()
{
   int count=0;
   for(int i=0;i<3;i++)
   {
      alertKnown[i]=haveHistory;
      if(!haveHistory) continue;
      datetime window=i==0 ? ledger.day : (i==1 ? ledger.week : ledger.month);
      if(lastWindow[i]!=window) alertActive[i]=false;
      lastWindow[i]=window;
      readings[i]=MathMax(0.0,-ledger.period[i].net);
   }
   alertKnown[3]=haveDD; readings[3]=currentDD;
   alertKnown[4]=online && market[0].fresh; readings[4]=market[0].points;
   alertKnown[5]=haveHistory; readings[5]=ledger.period[AllWindow].streak;
   for(int i=0;i<6;i++)
   {
      if(ThresholdCrossed(alertKnown[i],readings[i],limits[i],alertActive[i]))
      {
         string message="RM2 | "+AlertName(i)+(i==4 ? " "+_Symbol : "");
         Print(message);
         if(PopupAlerts) Alert(message);
      }
      if(alertKnown[i] && alertActive[i]) count++;
   }
   return count;
}
