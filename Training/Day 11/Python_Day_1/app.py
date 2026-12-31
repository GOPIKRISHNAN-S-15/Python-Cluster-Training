# # print("Welcome to python application")

# # student_name="Rahul"
# # course_name="Python Foundation"

# # print("Student Name: ",student_name)
# # print("Course Name: ",course_name)
import sys
def main():
    print("Application Started")
    if len(sys.argv)<2:
        print("Please Provide your name")
        return 
    name=sys.argv[1]
    print(f"Hello, {name}!")

if __name__=="__main__":
    main()
    
def greet():
    print("Hello Started")
    
def welcome():
    print("We are at Training")
#     print("Welcome to the Learner Management System")
    
# # if __name__=="__main__":
# #     main()

# import sys

# print(sys.argv)