a = [10, 20, 30]

b = a

del b

class Employee:
    pass

a = Employee()
b = Employee()

a.friend = b
b.friend = a

del a
del b