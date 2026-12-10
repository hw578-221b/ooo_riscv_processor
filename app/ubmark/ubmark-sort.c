//========================================================================
// ubmark-sort
//========================================================================

#include "ubmark-sort.h"
#include "ece4750.h"

// pass the array element directly, swap the array elements in place
inline void swap(int* a, int* b)
{
  int tmp;
  
  tmp = *a;
  *a = *b;
  *b = tmp;

  return;
}

// helper function to create max heap
// assume that the left and right subtrees are already valid max heaps
inline void heapify(int* arr, int root, int size)
{
  int left = (root << 1) + 1;
  int right = (root << 1) + 2;
  int largest = root;

  // don't need an explicit recursion termination condition 
  // when the root is a leaf, largest == root, and the function naturally returns

  if(left < size && arr[largest] < arr[left])
    largest = left;
  
  if(right < size && arr[largest] < arr[right])
    largest = right;
  
  if(largest != root) {
    swap(&arr[root], &arr[largest]);
    // recursively heapify the affected subtree until reaching leaf
    heapify(arr, largest, size);
  }
}
 
inline void build_max_heap(int* arr, int size)
{
  // starting from last non-leaf node (for an array with at least 2 elements)
  for(int i = (size >> 1) - 1; i>=0; i--) {
    heapify(arr, i, size);
  }
}

// // Alternative recursion method
// static void build_max_heap(int* arr, int root, int size)
// {
//   int left = (root << 1) + 1; 
//   int right = (root << 1) + 2;

//   if(root >= (size>>1))
//     return;
  
//   build_max_heap(arr, left, size);
//   build_max_heap(arr, right, size);
  
//   heapify(arr, root, size);
// }


//------------------------------------------------------------------------
// ubmark_sort
//------------------------------------------------------------------------

void ubmark_sort( int* x, int size )
{
  build_max_heap(x, size);

  for(int i=size-1; i>0; i--) {
    swap(&x[0], &x[i]);
    heapify(x, 0, i);
  }
}

// // This won't work as swapping the root with its child can destroy the 
// // heap property that your previous recursive calls established!
// static void build_max_heap(int* arr, int root, int size)
// {
//   int left = (root << 1) + 1;
//   int right = (root << 1) + 2;
//   int largest = root;

//   // if the current root node has no child node left (bottom layer) or itself doesn't exit
//   if(root > (size - 1) || ((root << 1) + 1) > (size - 1))
//     return;
    
//   build_max_heap(arr, left, size);
//   build_max_heap(arr, right, size);

//   if(left < size && arr[largest] < arr[left])
//     largest = left;
//   if(right < size && arr[largest] < arr[right])
//     largest = right;
  
//   swap(&arr[root], &arr[largest]);
// }
