//========================================================================
// Unit tests for ubmark sort
//========================================================================

#include "ece4750.h"
#include "ece4750-misc.h"
#include "ubmark-sort.h"
#include "ubmark-sort.dat"

//------------------------------------------------------------------------
// is_sorted
//------------------------------------------------------------------------
// Helper function that returns 1 if sorted and 0 if unsorted

int is_sorted( int* x, int n )
{
  for ( int i = 0; i < n-1; i++ ) {
    if ( x[i] > x[i+1] )
      return 0;
  }
  return 1;
}

//------------------------------------------------------------------------
// test_case_1_sort_basic
//------------------------------------------------------------------------

void test_case_1_sort_basic()
{
  ECE4750_CHECK( L"test_case_1_sort_basic" );

  int a[]     = { 4, 3, 6, 5, };
  int a_ref[] = { 3, 4, 5, 6, };

  ubmark_sort( a, 4 );

  for ( int i = 0; i < 4; i++ )
    ECE4750_CHECK_INT_EQ( a[i] , a_ref[i] );

  ECE4750_CHECK_INT_EQ( ece4750_get_heap_usage(), 0 );
}

void test_case_2_directed1()
{
  ECE4750_CHECK( L"test_case_2_directed1" );

  int a[]     = { 1, 9, 8, 7, 6, 3 };
  int a_ref[] = { 1, 3, 6, 7, 8, 9 };

  int length = sizeof(a) / sizeof(a[0]);

  ubmark_sort( a, length );

  for ( int i = 0; i < length; i++ )
    ECE4750_CHECK_INT_EQ( a[i] , a_ref[i] );

  ECE4750_CHECK_INT_EQ( ece4750_get_heap_usage(), 0 );
}

void test_case_3_directed2()
{
  ECE4750_CHECK( L"test_case_2_directed2" );

  int a[]     = { 1, 7, 3, 6, 10, 2, 4, 5 };
  int a_ref[] = { 1, 2, 3, 4, 5, 6, 7, 10 };

  int length = sizeof(a) / sizeof(a[0]);

  ubmark_sort( a, length );

  for ( int i = 0; i < length; i++ )
    ECE4750_CHECK_INT_EQ( a[i] , a_ref[i] );

  ECE4750_CHECK_INT_EQ( ece4750_get_heap_usage(), 0 );
}

void test_case_4_inOrder()
{
  ECE4750_CHECK( L"test_case_4_inOrder" );

  int a[]     = { 1, 2, 4, 5, 6, 7, 8, 9 };
  int a_ref[] = { 1, 2, 4, 5, 6, 7, 8, 9 };

  int length = sizeof(a) / sizeof(a[0]);

  ubmark_sort( a, length );

  for ( int i = 0; i < length; i++ )
    ECE4750_CHECK_INT_EQ( a[i] , a_ref[i] );

  ECE4750_CHECK_INT_EQ( ece4750_get_heap_usage(), 0 );
}

void test_case_5_reverse()
{
  ECE4750_CHECK( L"test_case_5_reverse" );

  int a[]     = { 9, 8, 7, 6, 5, 4, 3, 2 };
  int a_ref[] = { 2, 3, 4, 5, 6, 7, 8, 9 };

  int length = sizeof(a) / sizeof(a[0]);

  ubmark_sort( a, length );

  for ( int i = 0; i < length; i++ )
    ECE4750_CHECK_INT_EQ( a[i] , a_ref[i] );

  ECE4750_CHECK_INT_EQ( ece4750_get_heap_usage(), 0 );
}

void test_case_6_random()
{
  ECE4750_CHECK( L"test_case_6_random" );
  
  ece4750_srand(0xbeef);

  int a[100];

  for(int i=0; i < 100; i++) {
    a[i] = ece4750_rand();
  }

  int length = sizeof(a) / sizeof(a[0]);

  ubmark_sort( a, length );

  int sorted = is_sorted( a, length );
  
  ECE4750_CHECK_INT_EQ( sorted , 1 );

  ECE4750_CHECK_INT_EQ( ece4750_get_heap_usage(), 0 );
}

//------------------------------------------------------------------------
// main
//------------------------------------------------------------------------

int main( int argc, char** argv )
{
  __n = ( argc == 1 ) ? 0 : ece4750_atoi( argv[1] );

  if ( (__n <= 0) || (__n == 1 ) ) test_case_1_sort_basic();
  if ( (__n <= 0) || (__n == 2 ) ) test_case_2_directed1();
  if ( (__n <= 0) || (__n == 3 ) ) test_case_3_directed2();
  if ( (__n <= 0) || (__n == 4 ) ) test_case_4_inOrder();
  if ( (__n <= 0) || (__n == 5 ) ) test_case_5_reverse();
  if ( (__n <= 0) || (__n == 6 ) ) test_case_6_random();

  ece4750_wprintf( L"\n\n" );
  return ece4750_check_status;
}
