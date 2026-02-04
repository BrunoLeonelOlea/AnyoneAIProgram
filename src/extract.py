from typing import Dict

import pandas as pd
import requests
from pandas import DataFrame, read_csv, read_json, to_datetime


def get_public_holidays(public_holidays_url: str, year: str) -> DataFrame:
    """Get the public holidays for the given year for Brazil.

    Args:
        public_holidays_url (str): url to the public holidays.
        year (str): The year to get the public holidays for.

    Raises:
        SystemExit: If the request fails.

    Returns:
        DataFrame: A dataframe with the public holidays.
    """
    # response = requests.get(f"{public_holidays_url}/{year}/BR")
    # try:
    #     response.raise_for_status()
    #     dataframe = read_json(response.text)
    #     dataframe['date'] = to_datetime(dataframe['date'])
    #     df2 = dataframe.drop(columns=['types','counties'])
    #     return df2
    # except:
    #     response.SystemExit()

    try:
        response = requests.get(f"{public_holidays_url}/{year}/BR")
        response.raise_for_status()
    except requests.exceptions.RequestException as e:
        raise SystemExit(f"Failed to fetch holidays for {year}: {e}")
    df = pd.DataFrame(response.json())
    df = df.drop(columns=["types", "counties"], errors='ignore')
    df["date"] = pd.to_datetime(df["date"])
    return df

def extract(
    csv_folder: str, csv_table_mapping: Dict[str, str], public_holidays_url: str
) -> Dict[str, DataFrame]:
    """Extract the data from the csv files and load them into the dataframes.
    Args:
        csv_folder (str): The path to the csv's folder.
        csv_table_mapping (Dict[str, str]): The mapping of the csv file names to the
        table names.
        public_holidays_url (str): The url to the public holidays.
    Returns:
        Dict[str, DataFrame]: A dictionary with keys as the table names and values as
        the dataframes.
    """
    dataframes = {
        table_name: read_csv(f"{csv_folder}/{csv_file}")
        for csv_file, table_name in csv_table_mapping.items()
    }

    holidays = get_public_holidays(public_holidays_url, "2017")

    dataframes["public_holidays"] = holidays

    return dataframes
