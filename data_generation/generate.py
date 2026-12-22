import pandas as pd 
from sqlalchemy import create_engine, text
from dotenv import load_dotenv 
import os


load_dotenv()
db_name= os.getenv('DB_NAME')
db_user = os.getenv('DB_USER')
db_password = os.getenv('DB_PASSWORD')
db_port= os.getenv('DB_PORT')
db_host = os.getenv('DB_HOST')

connection_str = f"postgresql+psycopg2://{db_user}:{db_password}@{db_host}:{db_port}/{db_name}"
engine = create_engine(connection_str)

if not db_host and  not db_name and not db_password and not db_port and not db_user:
    print("please ensure env variable is set")
else:
    try:
        with engine.connect() as conn:
            result = conn.execute(
                text("SELECT current_user, current_database()")
            )
            print(result.fetchone())
            print("Connection succesful")
    except Exception as e:
        print(f"COnnection failed: {e}")
      


def generate_categories():
    categories = ['Food' ,  'Beverages','Bakery', 'Dairy and Chilled Goods', 'Pantry', 'Frozen Goods',
    'Snacks & Confectionery', 'Alcohol & Liquor', 'Cleaning','Health','Clothing','Homeware']
    df = pd.DataFrame(categories, columns=['Category'])
    df.to_sql( name='categories',con=engine,schema="urg.categories",if_exists="append",index=False)
    return df