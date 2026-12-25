/* Time of one steering step. STEP: function, INIT: its initialisation, IDX: its column in ref.bin, REP: calls per measurement */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <windows.h>
extern double STEP(const unsigned char M[19200]);
extern void INIT(void);
#define STR2(x) #x
#define STR(x) STR2(x)
static unsigned char B[400][19200]; static double V[400][7], t[400*15];
static int cmp(const void *a, const void *b) { double x = *(double*)a, y = *(double*)b; return (x>y)-(x<y); }
int main(void) {
  int n = 0, m = 0; volatile double s = 0; double worst = 0; LARGE_INTEGER q, a, b;
  FILE *f = fopen("frames.bin","rb"); while (n<400 && fread(B[n],1,19200,f)==19200) n++; fclose(f);
  f = fopen("ref.bin","rb"); fread(V,8,7*n,f); fclose(f);
  QueryPerformanceFrequency(&q); SetThreadAffinityMask(GetCurrentThread(),1); SetPriorityClass(GetCurrentProcess(),HIGH_PRIORITY_CLASS);
  INIT();
  for (int r=0; r<15; r++) for (int k=0; k<n; k++) {
    QueryPerformanceCounter(&a); for (int j=0; j<REP; j++) s += STEP(B[k]); QueryPerformanceCounter(&b);
    t[m++] = (double)(b.QuadPart-a.QuadPart)*1e6/q.QuadPart/REP; }
  for (int k=0; k<n; k++) { INIT(); double e = fabs(STEP(B[k])-V[k][IDX]); if (e>worst) worst = e; }
  qsort(t,m,8,cmp); printf("%-12s median %9.4f us   95th percentile %9.4f us   %d images   largest difference to MATLAB %.2g\n",STR(STEP),t[m/2],t[(int)(m*.95)],n,worst);
  return 0; }
