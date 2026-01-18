#include "sum.hpp"
#include <iostream>

int main() {
  int x{3}, y{4};
  std::cout << x << " + " << y << " = " << sum(x, y) << '\n';
  return 0;
}
