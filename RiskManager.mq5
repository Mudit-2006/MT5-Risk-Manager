#property strict
#property version "2.00"
#property description "2.0.0-beta.2 | Read-only preview. Alerts never execute trades."

#include "RiskMath.mqh"
#include "Include\Settings.mqh"
#include "Include\RiskCalculator.mqh"
#include "Include\Statistics.mqh"
#include "Include\DrawdownManager.mqh"
#include "Include\MarketMonitor.mqh"
#include "Include\AccountMonitor.mqh"
#include "Include\Languages.mqh"
#include "Include\AlertManager.mqh"
#include "Include\ReportExporter.mqh"

#include "Include\Dashboard.mqh"

int OnInit()
{
   if(!ValidSettings())
   {
      Print("RM2: check thresholds, costs, quote age and watchlist names.");
      return INIT_PARAMETERS_INCORRECT;
   }
   prefix="RM2."+IntegerToString((long)GetMicrosecondCount())+".";
   accountKey=StatePath();
   ResetReadings(); ResetAlerts();
   minimized=false; section=1; layoutDirty=true; noticeUntil=0;
   if(!EventSetTimer(1)) return INIT_FAILED;
   Refresh(false);
   return INIT_SUCCEEDED;
}
void OnTimer()
{
   string nextKey=StatePath();
   if(nextKey!="" && nextKey!=accountKey)
   {
      ResetReadings(); ResetAlerts(); accountKey=nextKey;
   }
   Refresh(false);
}
void OnTrade() { historyDirty=true; }
void OnChartEvent(const int id,const long &lparam,const double &dparam,const string &sparam)
{
   PanelEvent(id,sparam);
}
void OnDeinit(const int reason)
{
   EventKillTimer();
   ClearWidgets();
   ChartRedraw();
}
