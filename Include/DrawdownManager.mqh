// A transfer changes units of capital, preserving the pre-transfer
// drawdown fraction. The maximum records only observations made by this EA.
struct Watermark
{
   double high,worst,flow,capital;
   ulong first;
   int count;
};
bool Observe(Watermark &state,const double equity,const double flow)
{
   if(!MathIsValidNumber(equity) || !MathIsValidNumber(flow)) return false;
   double delta=flow-state.flow;
   if(state.high==0)
   {
      if(!Positive(equity)) return false;
      state.high=equity;
   }
   else if(delta!=0)
   {
      double before=equity-delta;
      if(Positive(before) && Positive(equity))
         state.high=MathMax(state.high,before)*(equity/before);
      else if(Positive(equity)) state.high=equity;
      else if(before>0 && equity==0) { state.high=0; state.flow=flow; return true; }
      else return false;
   }
   state.flow=flow;
   state.high=MathMax(state.high,equity);
   double drop=DrawdownPct(state.high,equity);
   if(!NonNegative(drop) || !Positive(state.high)) return false;
   state.worst=MathMax(state.worst,drop);
   return true;
}

// Terminal-local namespace. The file name never contains a raw login.
// This identifier separates accounts, it is not a security boundary.
string StatePath()
{
   string server=AccountInfoString(ACCOUNT_SERVER);
   long login=AccountInfoInteger(ACCOUNT_LOGIN);
   if(server=="" || login<=0) return "";
   string key=server+"|"+IntegerToString(login)+"|"+AccountInfoString(ACCOUNT_CURRENCY);
   ulong value=1469598103934665603;
   for(int i=0;i<StringLen(key);i++)
      value=(value^StringGetCharacter(key,i))*1099511628211;
   return "RM2_"+StringFormat("%016I64X",value)+".bin";
}

// Two fixed-size records. The commit marker goes last so an interrupted
// update normally leaves the other slot readable. Exclusive open serializes
// writers on different charts, failure is retried on the next sample.
struct StateRecord
{
   long revision;
   Watermark mark;
   long endRevision;
};
bool ReadRecord(const int h,const int slot,StateRecord &r)
{
   if(!FileSeek(h,slot*sizeof(StateRecord),SEEK_SET) ||
      FileReadStruct(h,r)!=sizeof(StateRecord)) return false;
   return r.revision>0 && r.endRevision==r.revision && r.mark.first>0 && r.mark.count>0 &&
          NonNegative(r.mark.high) && NonNegative(r.mark.worst) && MathIsValidNumber(r.mark.flow) &&
          MathIsValidNumber(r.mark.capital);
}
bool SyncWatermark(const string path,const Ledger &book,const double equity,const double capital,Watermark &out)
{
   if(path=="" || !MathIsValidNumber(capital)) return false;
   int h=FileOpen(path,FILE_BIN|FILE_READ|FILE_WRITE);
   if(h==INVALID_HANDLE) return false;
   StateRecord a,b,latest;
   ZeroMemory(latest);
   bool hasA=ReadRecord(h,0,a),hasB=ReadRecord(h,1,b);
   int slot=0;
   if(hasA) { latest=a; slot=1; }
   if(hasB && b.revision>latest.revision) { latest=b; slot=0; }
   if((latest.revision==0 && FileSize(h)>0) ||
      (latest.revision>0 && (latest.mark.first!=book.first || latest.mark.count>book.count)))
      { FileClose(h); return false; }
   // A changed booked balance without a corresponding history update can
   // be a transfer arriving before its deal. Defer the sample until synced.
   if(latest.revision>0 && latest.mark.count==book.count && latest.mark.capital!=capital &&
      latest.mark.flow==book.flow) { FileClose(h); return false; }
   out=latest.mark;
   out.capital=capital;
   if(!Observe(out,equity,book.flow)) { FileClose(h); return false; }
   out.first=book.first;
   out.count=book.count;
   bool ok=true;
   if(latest.revision==0 || latest.mark.count!=out.count || latest.mark.high!=out.high ||
      latest.mark.worst!=out.worst || latest.mark.flow!=out.flow)
   {
      latest.mark=out;
      latest.revision++;
      latest.endRevision=latest.revision;
      ok=FileSeek(h,slot*sizeof(StateRecord),SEEK_SET) && FileWriteStruct(h,latest)==sizeof(StateRecord);
      FileFlush(h);
   }
   FileClose(h);
   return ok && out.high>0;
}
