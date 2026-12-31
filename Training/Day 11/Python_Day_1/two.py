def add(a,b):
    return a+b

result =add(10,45)
print(result)

def add(a:int,b:int)->int:
    return a+b

def display_name(name:str)->None:
    print(name)
    
marks:list[int]=[10,20,30]
student_id:int|str=101
phone=str|None
result:int =add(10,45)
name:str="Sathish"
print(result)