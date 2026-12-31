class Employee:
    """Representing an employee
    working in an organisation.
    """

    def __init__(self, name, department, salary):
        self.name = name
        self.department = department
        self.salary = salary

    def display_details(self):
        """Display employee information."""
        print("Employee Name:", self.name)
        print("Department:", self.department)
        print("Salary:", self.salary)


emp1 = Employee("Arun", "Development", 25000)
emp2 = Employee("Priya", "Testing", 30000)

emp1.display_details()
print()
emp2.display_details()