//========================================================================
// mtbmark-sort
//========================================================================

#include "mtbmark-sort.h"
#include "ece4750.h"

// We include ubmark-sort.h so you can call the single-threaded sort
// (which is already tested!) in your multi-threaded sort if you want.

#include "ubmark-sort.h"

typedef struct 
{
  int* arr;
  int size;
} arg_t;

// merge two arrays
// first array goes from head to mid, second arrary goes from mid+1 to tail
void merge(int* arr, int head, int mid, int tail)
{
  int l1 = mid - head + 1;
  int l2 = tail - mid;

  int* arr1 = ece4750_malloc( l1 * (int)sizeof(int) );
  int* arr2 = ece4750_malloc( l2 * (int)sizeof(int) );

  int i, j;

  // copy arr data into the two tmp arrays
  for(i=l1-1; i>=0; i--)
    arr1[i] = arr[i+head];

  for(i=l2-1; i>=0; i--)
    arr2[i] = arr[i+mid+1];

  int k = head;
  i = 0;
  j = 0;
  // copy the smaller value of the two tmp arr into arr
  while(i < l1 && j < l2) {
    if(arr1[i] <= arr2[j])
      arr[k++] = arr1[i++];
    else
      arr[k++] = arr2[j++];
  }

  // copy the rest of value from the tmp arr into arr
  while(i < l1) {
    arr[k++] = arr1[i++];
  }

  while(j < l2) {
    arr[k++] = arr2[j++];
  }

  ece4750_free(arr1);
  ece4750_free(arr2);
}

// thread function
void work(void* arg_vptr) {

  arg_t* arg_ptr = (arg_t*) arg_vptr;

  int* arr_head = arg_ptr->arr;
  int block_size = arg_ptr->size;

  ubmark_sort(arr_head, block_size);
}

//------------------------------------------------------------------------
// mtbmark_sort
//------------------------------------------------------------------------

void mtbmark_sort( int* x, int size )
{
  int block_size = size >> 2;

  arg_t arg0 = {x, block_size};
  arg_t arg1 = {(x + block_size), block_size};
  arg_t arg2 = {(x + 2*block_size), block_size};
  arg_t arg3 = {(x + 3*block_size), (size - 3*block_size)};

  ece4750_bthread_spawn(1, &work, &arg1);
  ece4750_bthread_spawn(2, &work, &arg2);
  ece4750_bthread_spawn(3, &work, &arg3);

  work(&arg0);
  ece4750_bthread_join(1);
  merge(x, 0, block_size-1, 2*block_size-1);

  ece4750_bthread_join(2);
  ece4750_bthread_join(3);
  merge(x, 2*block_size, 3*block_size-1, size-1);

  merge(x, 0, 2*block_size-1, size-1);
}

