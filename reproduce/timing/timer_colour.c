/* Time of the colour detection, which all methods need first */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <windows.h>
extern void s_colour(const unsigned char I[57600], const unsigned char p[3], unsigned char M[19200]);
static unsigned char R[400][57603], B[400][19200], M[19200]; static double t[400*15];
static int cmp(const void *a, const void *b) { double x = *(double*)a, y = *(double*)b; return (x>y)-(x<y); }
int main(void) {
  int n = 0, m = 0, bad = 0; LARGE_INTEGER q, a, b;
  FILE *f = fopen("rgb.bin","rb"); while (n<400 && fread(R[n],1,57603,f)==57603) n++; fclose(f);
  f = fopen("frames.bin","rb"); fread(B,19200,n,f); fclose(f);
  QueryPerformanceFrequency(&q); SetThreadAffinityMask(GetCurrentThread(),1); SetPriorityClass(GetCurrentProcess(),HIGH_PRIORITY_CLASS);
  for (int r=0; r<15; r++) for (int k=0; k<n; k++) {
    QueryPerformanceCounter(&a); for (int j=0; j<20; j++) s_colour(R[k],R[k]+57600,M); QueryPerformanceCounter(&b);
    t[m++] = (double)(b.QuadPart-a.QuadPart)*1e6/q.QuadPart/20; if (memcmp(M,B[k],19200)) bad++; }
  qsort(t,m,8,cmp); printf("%-12s median %9.4f us   95th percentile %9.4f us   %d images   different images %d\n","s_colour",t[m/2],t[(int)(m*.95)],n,bad);
  return 0; }
