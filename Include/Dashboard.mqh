// Native chart objects. Cache each widget's last content, rebuild geometry
// only on a layout transition. Never claim any existing object namespace.
struct WidgetCache
{
   string key,text;
   color tone;
};
WidgetCache widgets[128];
int used=0,previousUsed=0,originX=12,originY=24,screenW=0,screenH=0;
int section=1,reportIndex=0,positionPage=0,alertCount=0;
bool minimized=false,layoutDirty=true,painted=false;
string prefix="",notice="";
ulong noticeUntil=0;
double scale=1,dpi=1;
color paper,card,field,ink,subtle,accent,up,down,warn,line,contrast;
string fontName;
int Px(const int n) { return (int)MathRound(scale*n); }
int PanelHeight() { return minimized ? 48 : (section<0 ? 244 : 518); }
void Colors()
{
   bool dark=palette==DarkUI;
   paper=dark ? C'13,21,34' : C'236,242,249';
   card=dark ? C'22,34,51' : clrWhite;
   field=dark ? C'33,48,68' : C'222,233,245';
   ink=dark ? C'234,242,252' : C'19,34,53';
   subtle=dark ? C'166,185,207' : C'72,94,117';
   accent=dark ? C'83,216,205' : C'5,107,114';
   up=dark ? C'105,226,159' : C'0,117,67';
   down=dark ? C'255,124,138' : C'185,37,59';
   warn=dark ? C'255,180,95' : C'165,75,4';
   line=dark ? C'45,63,84' : C'198,214,230';
   contrast=dark ? C'9,36,43' : clrWhite;
   fontName=locale==EnglishUI ? "Segoe UI" : "Nirmala UI";
}
color ProfitTone(const double v) { return v>0 ? up : (v<0 ? down : ink); }
void ShowNotice(const string text)
{
   notice=text; noticeUntil=GetTickCount64()+6000;
}
void ClearWidgets()
{
   if(prefix!="") ObjectsDeleteAll(0,prefix);
   previousUsed=0; used=0;
}
void ResizePanel(const int width,const int height,const double pixelRatio)
{
   screenW=width; screenH=height;
   dpi=MathMax(0.75,pixelRatio);
   scale=MathMax(0.62,MathMin(dpi,MathMin((screenW-4)/560.0,(screenH-4)/(double)PanelHeight())));
   originX=(int)MathMax(0,MathMin(originX,screenW-Px(560)));
   originY=(int)MathMax(0,MathMin(originY,screenH-Px(PanelHeight())));
}
void Widget(const string key,const ENUM_OBJECT kind,const int x,const int y,const int width,
            const int height,const string text,const color tone,const color fill,
            const int size=10,const bool right=false)
{
   if(used>=ArraySize(widgets)) return;
   int n=used++;
   string id=prefix+key;
   bool create=n>=previousUsed || widgets[n].key!=key;
   if(create)
   {
      if(n<previousUsed) ObjectDelete(0,prefix+widgets[n].key);
      if(!ObjectCreate(0,id,kind,0,0,0))
      {
         Print("RM2 chart object error ",GetLastError());
         layoutDirty=true;
         return;
      }
      ObjectSetInteger(0,id,OBJPROP_CORNER,CORNER_LEFT_UPPER);
      ObjectSetInteger(0,id,OBJPROP_XDISTANCE,originX+Px(x));
      ObjectSetInteger(0,id,OBJPROP_YDISTANCE,originY+Px(y));
      ObjectSetInteger(0,id,OBJPROP_SELECTABLE,key=="grip");
      ObjectSetInteger(0,id,OBJPROP_SELECTED,key=="grip");
      ObjectSetInteger(0,id,OBJPROP_HIDDEN,true);
      ObjectSetInteger(0,id,OBJPROP_ZORDER,key=="grip" ? 10 : (kind==OBJ_BUTTON || kind==OBJ_EDIT ? 5 : 0));
      ObjectSetString(0,id,OBJPROP_TOOLTIP,key=="grip" ? T("Drag","खींचें","ખેંચો") : "\n");
      if(kind!=OBJ_LABEL)
      {
         ObjectSetInteger(0,id,OBJPROP_XSIZE,Px(width));
         ObjectSetInteger(0,id,OBJPROP_YSIZE,Px(height));
         ObjectSetInteger(0,id,OBJPROP_BGCOLOR,fill);
         if(kind==OBJ_RECTANGLE_LABEL) ObjectSetInteger(0,id,OBJPROP_BORDER_TYPE,BORDER_FLAT);
         else ObjectSetInteger(0,id,OBJPROP_BORDER_COLOR,kind==OBJ_EDIT ? line : fill);
      }
      if(kind==OBJ_LABEL)
         ObjectSetInteger(0,id,OBJPROP_ANCHOR,right ? ANCHOR_RIGHT_UPPER : ANCHOR_LEFT_UPPER);
      if(kind==OBJ_EDIT) ObjectSetInteger(0,id,OBJPROP_ALIGN,ALIGN_CENTER);
      if(kind!=OBJ_RECTANGLE_LABEL)
      {
         ObjectSetInteger(0,id,OBJPROP_FONTSIZE,(int)MathMax(5,MathRound(size*scale/dpi)));
         bool strong=key=="brand" || key=="equity" || key=="dd" || key=="pl" ||
                     (section==1 && key=="v4") || kind==OBJ_BUTTON;
         ObjectSetString(0,id,OBJPROP_FONT,strong && locale==EnglishUI ? "Segoe UI Semibold" : fontName);
      }
      widgets[n].key=key;
      painted=true;
   }
   if(create || widgets[n].tone!=tone)
   {
      ObjectSetInteger(0,id,OBJPROP_COLOR,tone);
      widgets[n].tone=tone; painted=true;
   }
   if(kind!=OBJ_RECTANGLE_LABEL && (create || widgets[n].text!=text))
   {
      ObjectSetString(0,id,OBJPROP_TEXT,text=="" ? " " : text);
      widgets[n].text=text; painted=true;
   }
}
void Box(const string key,const int x,const int y,const int w,const int h,const color bg)
{
   Widget(key,OBJ_RECTANGLE_LABEL,x,y,w,h,"",bg,bg);
}
void Label(const string key,const int x,const int y,const string text,const color tone,
           const int size=10,const bool right=false)
{
   Widget(key,OBJ_LABEL,x,y,0,0,text,tone,paper,size,right);
}
void Button(const string key,const int x,const int y,const int width,const string text,const bool selected=false)
{
   Widget(key,OBJ_BUTTON,x,y,width,28,text,selected ? contrast : ink,selected ? accent : field,9);
}
void Edit(const string key,const int x,const string title,const double value)
{
   Label("l"+key,x,241,title,subtle,9);
   Widget(key,OBJ_EDIT,x,262,119,30,Compact(value),ink,field,10);
}
void PairRow(const int index,const string title,const string value,const color tone)
{
   string suffix=IntegerToString(index);
   Label("k"+suffix,28,211+31*index,title,subtle);
   Label("v"+suffix,532,211+31*index,value,tone,10,true);
}
string SessionLabel(const int state)
{
   if(state<0) return T("Unknown","अज्ञात","અજ્ઞાત");
   return state==1 ? T("Open","खुला","ખુલ્લું") : T("Closed","बंद","બંધ");
}
void SummaryStrip()
{
   Box("summary",14,50,532,62,card);
   Label("equityLabel",28,57,T("Equity","इक्विटी","ઇક્વિટી"),subtle,9);
   Label("plLabel",218,57,T("Floating P/L","खुला लाभ/हानि","ખુલ્લો નફો/નુકસાન"),subtle,9);
   Label("ddLabel",531,57,SectionName(2),subtle,9,true);
   Label("equity",28,77,online ? Cash(account.equity) : "—",ink,12);
   Label("pl",218,77,online ? F(account.floating,account.decimals) : "—",online ? ProfitTone(account.floating) : subtle,12);
   Label("dd",531,77,haveDD ? F(currentDD)+"%" : "—",haveDD && currentDD>0 ? down : ink,12,true);
   for(int i=0;i<8;i++)
      Button("nav"+IntegerToString(i),14+134*(i%4),120+34*(i/4),130,SectionName(i),i==section);
}
void OverviewPane()
{
   PairRow(0,T("Balance","शेष","બેલેન્સ"),Cash(account.balance),ink);
   PairRow(1,T("Free margin","उपलब्ध मार्जिन","ઉપલબ્ધ માર્જિન"),Cash(account.freeMargin),ink);
   PairRow(2,T("Margin used","प्रयुक्त मार्जिन","વપરાયેલ માર્જિન"),Cash(account.margin),ink);
   for(int i=0;i<3;i++)
   {
      double net=ledger.period[i].net;
      PairRow(3+i,PeriodName(i)+T(" · booked"," · दर्ज"," · નોંધાયેલ"),haveHistory ? Cash(net) : "—",
              haveHistory ? ProfitTone(net) : warn);
   }
   PairRow(6,T("Account mode","खाते का प्रकार","ખાતાનો પ્રકાર"),account.hedging ? "Hedging" : "Netting",accent);
   PairRow(7,T("Broker time","ब्रोकर समय","બ્રોકર સમય"),TimeToString(clockNow,TIME_DATE|TIME_SECONDS),ink);
}
void CalculatorPane()
{
   Button("side",28,204,120,draft.buy ? T("Buy","खरीद","ખરીદી") : T("Sell","बिक्री","વેચાણ"),true);
   Button("mode",156,204,120,draft.percent ? T("Risk %","जोखिम %","જોખમ %") : account.currency);
   Button("basis",284,204,120,draft.equity ? T("Equity","इक्विटी","ઇક્વિટી") : T("Balance","शेष","બેલેન્સ"));
   Button("reset",412,204,120,T("Reset","रीसेट","રીસેટ"));
   Edit("amount",28,draft.percent ? T("Risk %","जोखिम %","જોખમ %") : account.currency,draft.amount);
   Edit("stop",156,T("Stop price","स्टॉप मूल्य","સ્ટોપ ભાવ"),draft.stop);
   Edit("target",284,T("TP price","लक्ष्य मूल्य","લક્ષ્ય ભાવ"),draft.target);
   Edit("ratio",412,T("R if TP = 0","TP = 0 पर R","TP = 0 હોય તો R"),draft.ratio);
   PairRow(3,_Symbol+(draft.buy ? "  ·  Ask" : "  ·  Bid"),
           market[0].fresh ? F(draft.buy ? market[0].ask : market[0].bid,_Digits) : "—",ink);
   bool ok=status==SizeOK;
   Box("sizeBand",21,330,518,30,field);
   Label("k4",28,335,T("Size","आकार","કદ"),ink);
   Label("v4",532,334,ok ? Lots(plan.lots) : PlanMessage(),ok ? accent : warn,11,true);
   PairRow(5,T("Loss / budget","हानि / बजट","નુકસાન / બજેટ"),
           ok ? F(plan.loss,account.decimals)+" / "+Cash(plan.budget) : "—",ok ? down : subtle);
   PairRow(6,T("Margin estimate","अनुमानित मार्जिन","અંદાજિત માર્જિન"),ok ? Cash(plan.margin) : "—",ink);
   bool reward=ok && plan.target>0;
   PairRow(7,T("TP · net reward","TP · शुद्ध लाभ","TP · ચોખ્ખો નફો"),reward ?
           F(plan.target,_Digits)+"   ·   "+Cash(plan.reward)+"   ·   "+F(plan.multiple)+" R" : "—",
           reward ? ProfitTone(plan.reward) : subtle);
}
void DrawdownPane()
{
   PairRow(0,T("Adjusted peak","समायोजित शिखर","સમાયોજિત ટોચ"),haveDD ? Cash(water.high) : "—",ink);
   PairRow(1,T("Current","वर्तमान","હાલ"),haveDD ? F(currentDD)+"%" : "—",haveDD && currentDD>0 ? down : ink);
   PairRow(2,T("Worst observed","अधिकतम गिरावट","મહત્તમ ઘટાડો"),haveDD ? F(water.worst)+"%" : "—",down);
   PairRow(3,T("Alert level","चेतावनी स्तर","ચેતવણી સ્તર"),limits[3]>0 ? Compact(limits[3])+"%" : Off(),warn);
   PairRow(4,T("Net funding","शुद्ध जमा","ચોખ્ખી જમા"),haveHistory ? Cash(ledger.flow) : "—",ink);
   Label("ddNote",28,398,haveDD ?
      T("Local peak · adjusts for deposits and withdrawals","स्थानीय शिखर · जमा और निकासी समायोजित","સ્થાનિક ટોચ · જમા અને ઉપાડ સમાયોજિત") :
      T("Check history, equity and local state file","इतिहास, इक्विटी और फ़ाइल जाँचें","ઇતિહાસ, ઇક્વિટી અને ફાઇલ તપાસો"),haveDD ? subtle : warn);
   Label("ddScope",28,428,T("Only sampled equity is tracked.","केवल दर्ज इक्विटी मापी जाती है।","માત્ર નોંધાયેલી ઇક્વિટી માપવામાં આવે છે."),subtle);
}
void ExposurePane()
{
   if(!haveExposure) { Label("error",28,211,WaitData(),warn); return; }
   int pages=(int)MathMax(1,(exposure.count+3)/4);
   if(positionPage>=pages) positionPage=pages-1;
   PairRow(0,T("Positions / orders","पोज़िशन / ऑर्डर","પોઝિશન / ઓર્ડર"),
           IntegerToString(exposure.count)+" / "+IntegerToString(exposure.pending),ink);
   PairRow(1,T("No stop loss","बिना स्टॉप","સ્ટોપ વગર"),IntegerToString(exposure.unprotected),exposure.unprotected>0 ? warn : ink);
   PairRow(2,_Symbol+"  ·  Buy / Sell",Compact(exposure.longUsed)+" / "+Lots(exposure.shortUsed),accent);
   for(int j=0;j<4;j++)
   {
      int i=4*positionPage+j;
      if(i>=exposure.count) { PairRow(3+j,"","",ink); continue; }
      PositionLine p=positions[i];
      PairRow(3+j,p.symbol+(p.buy ? "  Buy " : "  Sell ")+Compact(p.lots)+(p.stop>0 ? "" : "  !"),
              Cash(p.profit),ProfitTone(p.profit));
   }
   Button("prev",28,424,70,"<");
   Label("page",280,428,IntegerToString(positionPage+1)+" / "+IntegerToString(pages),subtle);
   Button("next",462,424,70,">");
}

void MarketPane()
{
   Label("symbol",28,210,T("Symbol","प्रतीक","પ્રતીક"),subtle,9);
   Label("bid",228,210,"Bid",subtle,9,true);
   Label("ask",332,210,"Ask",subtle,9,true);
   Label("pts",424,210,"pt",subtle,9,true);
   Label("hours",532,210,T("Session","सत्र","સત્ર"),subtle,9,true);
   for(int i=0;i<=ArraySize(watch);i++)
   {
      MarketRow m=market[i];
      string id=IntegerToString(i);
      int y=241+30*i;
      Label("sym"+id,28,y,StringLen(m.symbol)>15 ? StringSubstr(m.symbol,0,13)+"…" : m.symbol,i==0 ? accent : ink,9);
      Label("bid"+id,228,y,m.fresh ? F(m.bid,m.digits) : "—",ink,9,true);
      Label("ask"+id,332,y,m.fresh ? F(m.ask,m.digits) : "—",ink,9,true);
      Label("pts"+id,424,y,m.fresh ? Compact(m.points) : T("Stale","पुराना","જૂનો"),
            !m.fresh || AtLimit(m.points,SpreadLimitPoints) ? warn : ink,9,true);
      Label("hours"+id,532,y,SessionLabel(m.session),m.session==1 ? up : subtle,9,true);
   }
}
void StatisticsPane()
{
   for(int i=0;i<4;i++)
      Button("period"+IntegerToString(i),28+128*i,204,120,PeriodName(i),reportIndex==i);
   Performance s=ledger.period[reportIndex];
   if(!haveHistory) { Label("error",28,258,WaitData(),warn); return; }
   PairRow(1,T("Booked net","दर्ज शुद्ध राशि","નોંધાયેલ ચોખ્ખી રકમ"),Cash(s.net),ProfitTone(s.net));
   PairRow(2,T("Exits · wins / losses","निकास · जीत / हार","એક્ઝિટ · જીત / હાર"),
           IntegerToString(s.exits)+"   ·   "+IntegerToString(s.wins)+" / "+IntegerToString(s.losses),ink);
   PairRow(3,T("Win rate","जीत दर","જીત દર"),s.exits>0 ? F(WinRate(s))+"%" : "—",ink);
   PairRow(4,T("Profit factor","लाभ गुणक","નફા ગુણક"),s.losses>0 ? F(ProfitFactor(s)) : "—",ink);
   PairRow(5,T("Avg win / loss","औसत जीत / हार","સરેરાશ જીત / હાર"),
           (s.wins>0 ? Cash(MeanWin(s)) : "—")+" / "+(s.losses>0 ? Cash(-MeanLoss(s)) : "—"),ink);
   PairRow(6,T("Avg win ÷ avg loss","औसत लाभ ÷ हानि","સરેરાશ નફો ÷ નુકસાન"),Payoff(s)>=0 ? F(Payoff(s)) : "—",accent);
   PairRow(7,AlertName(5),IntegerToString(s.streak),s.streak>0 ? down : ink);
}
void AlertsPane()
{
   for(int i=0;i<6;i++)
   {
      string reading=alertKnown[i] ? Compact(readings[i]) : "—";
      PairRow(i,AlertName(i),reading+"  /  "+(limits[i]>0 ? Compact(limits[i]) : Off()),
              alertKnown[i] && alertActive[i] ? warn : ink);
   }
   Label("limitTip",28,414,T("Current / threshold   ·   F7 to edit limits","वर्तमान / सीमा   ·   सीमा बदलने के लिए F7","હાલ / મર્યાદા   ·   બદલવા F7"),subtle);
}
void SettingsPane()
{
   Button("theme",28,206,246,palette==DarkUI ? T("Dark","गहरा","ઘેરો") : T("Light","हल्का","આછો"));
   Button("lang",286,206,246,T("English","हिन्दी","ગુજરાતી"));
   PairRow(2,T("Round trip / lot","प्रति लॉट लागत","લોટ દીઠ ખર્ચ"),Cash(draft.cost),ink);
   PairRow(3,T("Quote age limit","भाव आयु सीमा","ભાવની સમય મર્યાદા"),IntegerToString(MaxQuoteAgeSeconds)+" s",ink);
   PairRow(4,T("Popups","पॉपअप","પોપઅપ"),PopupAlerts ? T("On","चालू","ચાલુ") : Off(),ink);
   PairRow(5,T("Watchlist","निगरानी सूची","નિરીક્ષણ યાદી"),IntegerToString(ArraySize(watch))+" / 6",ink);
   Label("tip1",28,409,T("F7 opens EA inputs. Chart edits reset on reload.","F7 से इनपुट बदलें। चार्ट बदलाव अस्थायी हैं।","F7 થી ઇનપુટ બદલો. ચાર્ટ ફેરફાર અસ્થાયી છે."),subtle);
   Label("tip2",28,435,"MT5 Risk Manager    ·    "+RM_VERSION,accent,9);
}
void Paint()
{
   static bool wasOnline=false,wasExposure=false,wasHistory=false;
   if(wasOnline!=online || (section==3 && wasExposure!=haveExposure) ||
      (section==5 && wasHistory!=haveHistory)) layoutDirty=true;
   wasOnline=online; wasExposure=haveExposure; wasHistory=haveHistory;
   if(layoutDirty)
   {
      ClearWidgets();
      ResizePanel((int)ChartGetInteger(0,CHART_WIDTH_IN_PIXELS),(int)ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS),
                  TerminalInfoInteger(TERMINAL_SCREEN_DPI)/96.0);
      Colors(); layoutDirty=false;
   }
   painted=false; used=0;
   Box("panel",0,0,560,PanelHeight(),paper);
   Box("grip",14,12,22,23,accent);
   Box("notch1",20,20,10,2,contrast);
   Box("notch2",20,25,10,2,contrast);
   Label("brand",49,11,"MT5   /   Risk Manager",ink,12);
   string headline=online ? (alertCount>0 ? SectionName(6)+"  "+IntegerToString(alertCount) :
                   T("Read only","केवल निगरानी","માત્ર નિરીક્ષણ")) : T("Offline","ऑफ़लाइन","ઑફલાઇન");
   Label("badge",491,14,headline,!online || alertCount>0 ? warn : accent,9,true);
   Button("min",506,10,40,minimized ? "+" : "−");
   if(!minimized)
   {
      SummaryStrip();
      if(section>=0)
      {
         Box("content",14,192,532,272,card);
         if(!online && section!=7)
            Label("offline",28,213,T("Waiting for a broker connection","ब्रोकर कनेक्शन की प्रतीक्षा","બ્રોકર જોડાણની રાહ જુઓ"),warn);
         else switch(section)
         {
            case 0: OverviewPane(); break;
            case 1: CalculatorPane(); break;
            case 2: DrawdownPane(); break;
            case 3: ExposurePane(); break;
            case 4: MarketPane(); break;
            case 5: StatisticsPane(); break;
            case 6: AlertsPane(); break;
            case 7: SettingsPane(); break;
         }
      }
      string foot=T("Estimates only   ·   No orders sent","केवल अनुमान   ·   कोई ऑर्डर नहीं","માત્ર અંદાજ   ·   કોઈ ઓર્ડર નથી");
      if(online && !haveHistory) foot=T("History unavailable","इतिहास अनुपलब्ध","ઇતિહાસ ઉપલબ્ધ નથી");
      else if(online && !haveDD) foot=T("Drawdown unavailable","गिरावट अनुपलब्ध","ઘટાડો ઉપલબ્ધ નથી");
      bool recent=GetTickCount64()<noticeUntil;
      Label("foot",40,PanelHeight()-36,recent ? notice : foot,
            recent || !haveHistory || !haveDD ? warn : subtle,9);
      Button("csv",412,PanelHeight()-42,134,T("Export CSV","CSV सहेजें","CSV સાચવો"));
   }
   for(int i=used;i<previousUsed;i++) ObjectDelete(0,prefix+widgets[i].key);
   previousUsed=used;
   if(painted) ChartRedraw();
}

// Do not let StringToDouble silently accept partial strings or a comma.
// Invalid edits invalidate the preview until corrected or reset.
double ParseEdit(string text)
{
   StringTrimLeft(text); StringTrimRight(text);
   int n=StringLen(text),decimals=0;
   bool dot=false;
   if(n==0 || n>18) return -1;
   for(int i=0;i<n;i++)
   {
      ushort c=StringGetCharacter(text,i);
      if(c=='.' && !dot && i>0 && i<n-1) { dot=true; continue; }
      if(c<'0' || c>'9') return -1;
      if(dot && ++decimals>8) return -1;
   }
   double v=StringToDouble(text);
   return NonNegative(v) ? v : -1;
}
void Refresh(const bool exporting)
{
   SampleAccount(exporting);
   alertCount=EvaluateAlerts();
   if(exporting) ShowNotice(ExportReport() ? T("Saved in MQL5/Files","MQL5/Files में सहेजा","MQL5/Files માં સાચવ્યું") :
                            T("Export failed · check history and files","निर्यात विफल · इतिहास और फ़ाइल जाँचें","નિકાસ નિષ્ફળ · ઇતિહાસ અને ફાઇલ તપાસો"));
   Paint();
}
void PanelEvent(const int eventId,const string id)
{
   if(eventId==CHARTEVENT_CHART_CHANGE)
   {
      if(screenW!=ChartGetInteger(0,CHART_WIDTH_IN_PIXELS) || screenH!=ChartGetInteger(0,CHART_HEIGHT_IN_PIXELS))
         { layoutDirty=true; Paint(); }
      return;
   }
   if(StringFind(id,prefix)!=0) return;
   string key=StringSubstr(id,StringLen(prefix));
   if(eventId==CHARTEVENT_OBJECT_DRAG && key=="grip")
   {
      originX=(int)ObjectGetInteger(0,id,OBJPROP_XDISTANCE)-Px(14);
      originY=(int)ObjectGetInteger(0,id,OBJPROP_YDISTANCE)-Px(12);
      layoutDirty=true; Paint(); return;
   }
   if(eventId==CHARTEVENT_OBJECT_ENDEDIT)
   {
      double v=ParseEdit(ObjectGetString(0,id,OBJPROP_TEXT));
      if(key=="amount") draft.amount=v;
      else if(key=="stop") draft.stop=v;
      else if(key=="target") draft.target=v;
      else if(key=="ratio") draft.ratio=v;
      else return;
      if(v<0) ShowNotice(T("Use decimal numbers, e.g. 1.25","दशमलव का उपयोग करें, जैसे 1.25","દશાંશ વાપરો, જેમ કે 1.25"));
      Refresh(false); return;
   }
   if(eventId!=CHARTEVENT_OBJECT_CLICK) return;
   if(key=="grip" || key=="amount" || key=="stop" || key=="target" || key=="ratio") return;
   if(key=="min") minimized=!minimized;
   else if(StringFind(key,"nav")==0)
   {
      int index=(int)StringToInteger(StringSubstr(key,3));
      if(index<0 || index>=8) return;
      section=index==section ? -1 : index;
   }
   else if(StringFind(key,"period")==0)
   {
      int index=(int)StringToInteger(StringSubstr(key,6));
      if(index<0 || index>=4) return;
      reportIndex=index;
   }
   else if(key=="theme") palette=palette==DarkUI ? LightUI : DarkUI;
   else if(key=="lang") locale=(PanelLanguage)(((int)locale+1)%3);
   else if(key=="side") draft.buy=!draft.buy;
   else if(key=="basis") draft.equity=!draft.equity;
   else if(key=="mode") { draft.percent=!draft.percent; draft.amount=draft.percent ? RiskPercent : RiskCash; }
   else if(key=="reset")
   {
      draft.buy=Side==PlanBuy; draft.equity=Basis==UseEquity; draft.percent=Mode==PercentRisk;
      draft.amount=draft.percent ? RiskPercent : RiskCash;
      draft.stop=StopPrice; draft.target=TargetPrice; draft.ratio=TargetR;
   }
   else if(key=="prev") positionPage=(int)MathMax(0,positionPage-1);
   else if(key=="next") positionPage++;
   else if(key!="csv") return;
   ObjectSetInteger(0,id,OBJPROP_STATE,false);
   layoutDirty=key!="csv";
   Refresh(key=="csv");
}
