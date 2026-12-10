//========================================================================
// mtbmark-sort
//========================================================================
// This microbenchmark sorts an array of integers.

#ifndef MTBMARK_SORT_H
#define MTBMARK_SORT_H

void merge(int* arr, int head, int mid, int tail);

void mtbmark_sort( int* x, int size );

#endif /* MTBMARK_SORT_H */

