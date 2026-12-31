import sys
def main():
    if len(sys.argv)<2:
        print("Please provide your name")
        return
    name=sys.argv[1]
    print(f"Welcome to Python Training, {name}!")
    
if __name__=="__main__":
    main()
    