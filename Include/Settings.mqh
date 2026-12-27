// Inputs keep the v1 / beta.1 names where the meaning is unchanged.
#define RM_VERSION "2.0.0-beta.2"
enum PlanSide { PlanBuy, PlanSell };
enum CapitalBase { UseEquity, UseBalance };
enum RiskMode { PercentRisk, CashRisk };
enum PanelLanguage { EnglishUI, HindiUI, GujaratiUI };
enum PanelTheme { DarkUI, LightUI };

input group "Position preview | account currency"
input PlanSide Side=PlanBuy;
input CapitalBase Basis=UseEquity;
input RiskMode Mode=PercentRisk;
input double RiskPercent=0.50;
input double RiskCash=50;
input double StopPrice=0;         // Absolute stop, zero leaves sizing off
input double TargetPrice=0;       // Absolute TP, zero uses TargetR
input double TargetR=0;           // Desired net R if TP is zero, zero disables
input double CostsPerLot=0;       // Commission + extra round-trip costs per lot
input int MaxQuoteAgeSeconds=60;
input group "Alerts | zero disables a threshold"
input double DailyLossCash=0;
input double WeeklyLossCash=0;
input double MonthlyLossCash=0;
input double DrawdownLimitPct=0;
input double SpreadLimitPoints=0; // Chart symbol, in broker points
input int LossStreakLimit=0;
input bool PopupAlerts=false;
input group "Display"
input PanelLanguage Language=EnglishUI;
input PanelTheme Theme=DarkUI;
input string Watchlist="";        // Up to six exact Market Watch names

struct PlanInputs
{
   bool buy,percent,equity;
   double amount,stop,target,ratio,cost;
};
PlanInputs draft;
PanelLanguage locale;
PanelTheme palette;
string watch[];
bool ValidSettings()
{
   if(!NonNegative(CostsPerLot) || MaxQuoteAgeSeconds<1 ||
      !NonNegative(DailyLossCash) || !NonNegative(WeeklyLossCash) ||
      !NonNegative(MonthlyLossCash) || !NonNegative(DrawdownLimitPct) ||
      !NonNegative(SpreadLimitPoints) || LossStreakLimit<0) return false;
   ArrayFree(watch);
   if(Watchlist!="")
   {
      int n=StringSplit(Watchlist,',',watch);
      if(n<1 || n>6) return false;
      for(int i=0;i<n;i++)
      {
         StringTrimLeft(watch[i]); StringTrimRight(watch[i]);
         if(watch[i]=="" || watch[i]==_Symbol) return false;
         for(int j=0;j<i;j++) if(watch[i]==watch[j]) return false;
      }
   }
   draft.buy=Side==PlanBuy; draft.percent=Mode==PercentRisk;
   draft.equity=Basis==UseEquity;
   draft.amount=draft.percent ? RiskPercent : RiskCash;
   draft.stop=StopPrice; draft.target=TargetPrice;
   draft.ratio=TargetR; draft.cost=CostsPerLot;
   locale=Language; palette=Theme;
   return true;
}
