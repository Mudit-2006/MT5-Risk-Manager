#property strict
#property description "Offline synthetic checks. Use a blank, disconnected EURUSD chart in an empty portable terminal."
#include "..\RiskMath.mqh"
#include "..\Include\Settings.mqh"
#include "..\Include\RiskCalculator.mqh"
#include "..\Include\Statistics.mqh"
#include "..\Include\DrawdownManager.mqh"
#include "..\Include\MarketMonitor.mqh"
#include "..\Include\AccountMonitor.mqh"
#include "..\Include\Languages.mqh"
#include "..\Include\AlertManager.mqh"
#include "..\Include\ReportExporter.mqh"
#include "..\Include\Dashboard.mqh"

int failures=0,checks=0;
void Check(const bool result,const string label)
{
   checks++;
   if(!result) { Print("FAIL ",label); failures++; }
}
void LogicChecks()
{
   Check(SizeLots(50,500,.01,100,.01)==.1,"gold");
   Check(SizeLots(50,507,.01,100,.01)==.09,"costs");
   Check(ValidStop(true,2399.8,2400,2395,.01,.5),"buy");
   Check(!ValidStop(false,2399.8,2400,2400.005,.01,0),"grid");
   Check(!TargetAllowed(true,100,100.05,100.10,.01,.2),"target gap");
   Check(ParseEdit(" 1.25 ")==1.25 && ParseEdit(".")<0 && ParseEdit("1,2")<0 &&
         ParseEdit("3x")<0 && ParseEdit("-2")<0 && ParseEdit("0.000000001")<0,"edits");
   Check(CalendarStart(D'2026.03.01 00:00:01',ledger) && ledger.day==D'2026.03.01' &&
         ledger.week==D'2026.02.23' && ledger.month==ledger.day,"Sunday midnight");
   Check(CalendarStart(D'2026.03.02 00:00:00',ledger) && ledger.day==ledger.week,"Monday midnight");
   Check(InSession(82800,3600,3599,true) && !InSession(82800,3600,3600,true),"overnight");
   Check(!ExportReport(),"offline export");
   originX=5000; originY=-200;
   ResizePanel(480,400,1.5);
   Check(originX>=0 && originX+Px(560)<=480 && originY==0 && Px(518)<=400,"small chart");
   ResizePanel(1920,1200,2.0);
   Check(Px(560)==1120 && Px(518)==1036,"200 percent DPI");
   originX=12; originY=24;
   bool latch=false;
   Check(ThresholdCrossed(true,3,3,latch) && !ThresholdCrossed(false,0,3,latch) &&
         !ThresholdCrossed(true,4,3,latch) && !ThresholdCrossed(true,2,3,latch) &&
         ThresholdCrossed(true,3,3,latch),"rearm");
}
void StateChecks()
{
   string path="RM2_Check_"+IntegerToString((long)GetMicrosecondCount())+".bin";
   if(FileIsExist(path)) { Check(false,"scratch path in use"); return; }
   Watermark sample;
   Ledger trial;
   ZeroMemory(trial);
   trial.count=1; trial.first=101; trial.flow=10000;
   Check(SyncWatermark(path,trial,10000,10000,sample) && sample.high==10000,"first peak");
   Check(SyncWatermark(path,trial,9700,10000,sample) && sample.worst==3,"observed low");
   trial.count++; trial.flow+=9700;
   Check(SyncWatermark(path,trial,19400,19700,sample) && sample.high==20000,"deposit");
   trial.count++; trial.flow-=9700;
   Check(SyncWatermark(path,trial,9700,10000,sample) && sample.high==10000,"withdrawal");
   ZeroMemory(sample);
   Check(SyncWatermark(path,trial,9900,10000,sample) && sample.worst==3 && sample.high==10000,"reload");
   Check(!SyncWatermark(path,trial,8900,9000,sample),"defer unposted withdrawal");
   trial.count=1;
   Check(!SyncWatermark(path,trial,9900,10000,sample),"history shrank");
   Check(FileDelete(path),"remove scratch");
}
void Fixture()
{
   ResetAlerts();
   online=true; haveHistory=true; haveDD=true; haveExposure=true;
   clockNow=D'2026.03.03 12:00';
   ZeroMemory(ledger);
   CalendarStart(clockNow,ledger);
   AddDeal(ledger,clockNow-86400,DEAL_TYPE_BALANCE,DEAL_ENTRY_IN,10000,0,0,0);
   AddDeal(ledger,clockNow-86400,DEAL_TYPE_BUY,DEAL_ENTRY_OUT,-50,-2,0,0);
   AddDeal(ledger,clockNow-100,DEAL_TYPE_SELL,DEAL_ENTRY_OUT,90,-3,-1,-1);
   AddDeal(ledger,clockNow-50,DEAL_TYPE_BUY,DEAL_ENTRY_IN,0,-3,0,0);
   AddDeal(ledger,clockNow,DEAL_TYPE_BUY,DEAL_ENTRY_OUT_BY,-30,-2,0,0);
   Check(ledger.period[0].net==50 && ledger.period[3].net==-2 && ledger.flow==10000,"cash");
   Check(WinRate(ledger.period[0])==50 && ledger.period[3].streak==1,"exits");
   account.currency="USD"; account.equity=10000; account.balance=9998; account.floating=2;
   account.margin=120; account.freeMargin=9880; account.decimals=2; account.hedging=true;
   exposure.count=1; exposure.longUsed=.1;
   ArrayResize(positions,1);
   positions[0].symbol="EURUSD"; positions[0].lots=.1; positions[0].profit=2;
   positions[0].buy=true; positions[0].stop=1.08;
   market[0].symbol="EURUSD"; market[0].bid=1.08410; market[0].ask=1.08420;
   market[0].fresh=true; market[0].points=10; market[0].digits=5; market[0].session=1;
   draft.stop=1.08220; draft.target=1.08820; draft.cost=7;
   plan.lots=.24; plan.loss=49.68; plan.budget=50; plan.margin=260.21;
   plan.target=draft.target; plan.reward=94.32; plan.multiple=plan.reward/plan.loss;
   status=SizeOK;
   water.high=10200; water.worst=3; currentDD=DrawdownPct(water.high,account.equity);
   alertCount=EvaluateAlerts();
}
void UiChecks()
{
   prefix="RM2.fixture."+IntegerToString((long)GetMicrosecondCount())+".";
   int initial=ObjectsTotal(0);
   for(int lang=0;lang<3;lang++)
   {
      locale=(PanelLanguage)lang;
      for(int style=0;style<2;style++)
      {
         palette=(PanelTheme)style;
         for(section=0;section<8;section++)
         {
            layoutDirty=true; Paint();
            int count=ObjectsTotal(0);
            Check(count==initial+used,"object count");
            Paint();
            Check(ObjectsTotal(0)==count && !painted,"stable repaint");
            if(section==1 && style==0 && lang==0)
            {
               Check(ObjectGetString(0,prefix+"v4",OBJPROP_TEXT)=="0.24 lots","preview");
               status=NoQuote; Paint();
               Check(ObjectGetString(0,prefix+"v5",OBJPROP_TEXT)=="—","clear loss");
               status=SizeOK; Paint();
            }
         }
      }
   }
   section=-1; layoutDirty=true; Paint();
   Check(ObjectFind(0,prefix+"content")<0,"collapse");
   minimized=true; layoutDirty=true; Paint();
   Check(used==7 && ObjectFind(0,prefix+"csv")<0,"minimize");
   minimized=false; section=1; locale=EnglishUI; palette=DarkUI; layoutDirty=true; Paint();
   Check(ObjectFind(0,prefix+"stop")>=0,"restore");
   // Only capture this synthetic fixture when explicitly enabled at compile time.
#ifdef RM_CAPTURE_FIXTURE
   bool previousChart=(bool)ChartGetInteger(0,CHART_SHOW);
   ChartSetInteger(0,CHART_SHOW,false);
   // Request a fixed-size chart image, independent of the terminal window.
   ClearWidgets(); originX=0; originY=0; scale=1.5; Paint(); Sleep(500);
   Check(ChartScreenShot(0,"RM2-Fictional.png",840,777,ALIGN_LEFT),"screenshot");
   Sleep(500);
   ClearWidgets(); locale=GujaratiUI; palette=LightUI; Colors(); Paint(); Sleep(500);
   Check(ChartScreenShot(0,"RM2-Gujarati.png",840,777,ALIGN_LEFT),"light screenshot");
   Sleep(500);
   ClearWidgets(); locale=HindiUI; section=5; reportIndex=3; Colors(); Paint(); Sleep(500);
   Check(ChartScreenShot(0,"RM2-Hindi.png",840,777,ALIGN_LEFT),"statistics screenshot");
   Sleep(500);
   ChartSetInteger(0,CHART_SHOW,previousChart);
#endif
   ResetReadings(); Paint();
   Check(ObjectFind(0,prefix+"v4")<0,"offline cleared");
   PanelEvent(CHARTEVENT_OBJECT_CLICK,prefix+"min");
   Check(minimized && ObjectFind(0,prefix+"nav0")<0,"minimize event");
   PanelEvent(CHARTEVENT_OBJECT_CLICK,prefix+"min");
   PanelEvent(CHARTEVENT_OBJECT_CLICK,prefix+"nav7");
   Check(!minimized && section==7,"settings event");
   PanelLanguage saved=locale;
   PanelEvent(CHARTEVENT_OBJECT_CLICK,prefix+"lang");
   Check(locale!=saved,"language event");
   ObjectSetInteger(0,prefix+"grip",OBJPROP_XDISTANCE,60);
   PanelEvent(CHARTEVENT_OBJECT_DRAG,prefix+"grip");
   Check(originX>=0 && originX<60,"drag clamp");
   ClearWidgets();
   Check(ObjectsTotal(0)==initial,"cleanup");
}
void OnStart()
{
   if(AccountInfoInteger(ACCOUNT_LOGIN)!=0 || TerminalInfoInteger(TERMINAL_CONNECTED) || (_Symbol!="EURUSD" && _Symbol!="RM2Demo"))
      { Print("Skipped. Use a new offline EURUSD sandbox with no accounts."); return; }
   Check(ValidSettings(),"defaults");
   LogicChecks(); StateChecks(); Fixture();
   Check(ExportReport(),"write fixture csv");
   Check(!SafeText("ABC,DEF") && !SafeText("A\nB") && !SafeText("A\"B"),"CSV fields");
   limits[4]=5;
   Check(EvaluateAlerts()==1 && alertActive[4],"spread hit");
   market[0].fresh=false;
   Check(EvaluateAlerts()==0 && alertActive[4],"stale preserves latch");
   market[0].fresh=true; market[0].points=1;
   Check(EvaluateAlerts()==0 && !alertActive[4],"spread recovery");
   market[0].points=10; limits[4]=0;
   UiChecks();
   Print("RM2 native checks ",checks,", failures ",failures);
}
