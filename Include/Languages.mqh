string T(const string en,const string hi,const string gu)
{
   if(locale==HindiUI) return hi;
   return locale==GujaratiUI ? gu : en;
}
string F(const double x,const int digits=2) { return DoubleToString(x,digits); }
string Compact(const double x)
{
   string value=F(x,8);
   while(StringLen(value)>0 && StringSubstr(value,StringLen(value)-1)=="0")
      value=StringSubstr(value,0,StringLen(value)-1);
   if(StringLen(value)>0 && StringSubstr(value,StringLen(value)-1)==".")
      value=StringSubstr(value,0,StringLen(value)-1);
   return value;
}
string Cash(const double x) { return F(x,account.decimals)+" "+account.currency; }
string Lots(const double x) { return Compact(x)+T(" lots"," लॉट"," લોટ"); }
string Off() { return T("Off","बंद","બંધ"); }
string WaitData() { return T("Data unavailable","डेटा उपलब्ध नहीं","ડેટા ઉપલબ્ધ નથી"); }
string PeriodName(const int index)
{
   if(index==0) return T("Today","आज","આજે");
   if(index==1) return T("Week","सप्ताह","અઠવાડિયું");
   if(index==2) return T("Month","महीना","મહિનો");
   return T("All history","पूरा इतिहास","બધો ઇતિહાસ");
}
string SectionName(const int index)
{
   switch(index)
   {
      case 0: return T("Overview","खाता","ખાતું");
      case 1: return T("Calculator","गणना","ગણતરી");
      case 2: return T("Drawdown","गिरावट","ઘટાડો");
      case 3: return T("Exposure","पोज़िशन","પોઝિશન");
      case 4: return T("Markets","बाज़ार","બજાર");
      case 5: return T("Statistics","आँकड़े","આંકડા");
      case 6: return T("Alerts","चेतावनी","ચેતવણી");
   }
   return T("Settings","सेटिंग","સેટિંગ");
}
string AlertName(const int index)
{
   switch(index)
   {
      case 0: return T("Daily loss","दैनिक हानि","દૈનિક નુકસાન");
      case 1: return T("Weekly loss","साप्ताहिक हानि","સાપ્તાહિક નુકસાન");
      case 2: return T("Monthly loss","मासिक हानि","માસિક નુકસાન");
      case 3: return SectionName(2)+" %";
      case 4: return T("Spread (pt)","स्प्रेड (अंक)","સ્પ્રેડ (પોઇન્ટ)");
   }
   return T("Losing exits in a row","लगातार घाटे","સતત નુકસાન");
}
string PlanMessage()
{
   switch(status)
   {
      case NoQuote: return T("Missing or stale quote","भाव नहीं है या पुराना है","ભાવ મળ્યો નથી કે જૂનો છે");
      case InvalidStop: return draft.buy ?
         T("Set SL below Bid on tick grid","SL बिड से नीचे रखें","SL બિડથી નીચે રાખો") :
         T("Set SL above Ask on tick grid","SL आस्क से ऊपर रखें","SL આસ્કથી ઉપર રાખો");
      case InvalidTP: return T("Check TP, R and distance","TP, R और दूरी जाँचें","TP, R અને અંતર તપાસો");
      case InvalidRisk: return T("Check risk and funds","जोखिम और राशि जाँचें","જોખમ અને રકમ તપાસો");
      case TooSmall: return T("Lot limit or budget too small","लॉट सीमा या बजट कम है","લોટ મર્યાદા અથવા બજેટ ઓછું છે");
      case OverBudget: return T("Loss exceeds budget","हानि बजट से अधिक","નુકસાન બજેટથી વધુ");
      case MarginFailed: return T("Margin missing or too low","मार्जिन जाँचें","માર્જિન તપાસો");
      case Restricted: return T("Broker restricts this plan","ब्रोकर की सीमा","બ્રોકરની મર્યાદા");
      case SizeOK: return "";
   }
   return T("Check contract or conversion","अनुबंध या विनिमय जाँचें","કરાર કે વિનિમય તપાસો");
}
