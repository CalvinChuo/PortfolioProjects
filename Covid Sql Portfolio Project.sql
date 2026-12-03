Select location, date, total_cases, new_cases, total_deaths, population
from PortfolioProject..CovidDeaths
order by 1,2

--Looking at Total Cases vs Total Deaths
--Show likelihood of dying if you contact covid in your country
Select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from PortfolioProject..CovidDeaths
where location = 'Malaysia'
order by 1,2

--Looking at Total Cases vs Population
Select location, date, total_cases, population, (total_cases/population)*100 as CasePercentage
from PortfolioProject..CovidDeaths
where location = 'Malaysia'
order by 1,2


--Looking at Country with Highest Infection Rate compared to Population
Select location, population, Max(total_cases) as HighestInfection, Max((total_cases/population))*100 as InfectPercentage
from PortfolioProject..CovidDeaths
Group by location, Population
order by InfectPercentage desc


--Showing Countries with Highest Death count per Population
Select location, Max(cast(total_deaths as int)) as TotalDeathCount
from PortfolioProject..CovidDeaths
where continent is not null
Group by location
order by TotalDeathCount desc

--Filter through continent
Select location, Max(cast(total_deaths as int)) as TotalDeathCount
from PortfolioProject..CovidDeaths
where continent is null
Group by location
order by TotalDeathCount desc

--Showing Continents with the highest death count per population
Select continent, Max(cast(total_deaths as int)) as TotalDeathCount, Max((total_deaths/population))*100 as DeathPerPopulation
from PortfolioProject..CovidDeaths
where continent is not null
Group by continent
order by 3 desc

--Global Numbers
Select SUM(new_cases) as TotalCase, sum(cast(new_deaths as float)) as TotalDeaths, sum(cast(new_deaths as float))/sum(new_cases)*100 as DeathPercentage
from PortfolioProject..CovidDeaths
where continent is not null
--Group by date
order by 1,2


--Looking at Total Population vs Vaccinations
With PopvsVac (Continent, Location, Date, Population, New_Vaccinations, CumulativeVaccination)
as
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, sum(cast(new_vaccinations as float)) OVER (Partition by dea.location Order by dea.location, dea.date) as CumulativeVaccination
from PortfolioProject..CovidDeaths dea
join PortfolioProject..CovidVaccination vac
	on dea.location = vac.location 
	and dea.date = vac.date
where dea.continent is not null
)
Select *, (CumulativeVaccination/Population)*100 as Percentage
from PopvsVac
order by 2,3


--Temp Table
Drop Table if exists #PercentPopulationVaccinated
Create Table #PercentPoopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccination numeric,
CumulativeVaccination numeric
)

Insert into	#PercentPoopulationVaccinated
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, sum(cast(new_vaccinations as float)) OVER (Partition by dea.location Order by dea.location, dea.date) as CumulativeVaccination
from PortfolioProject..CovidDeaths dea
join PortfolioProject..CovidVaccination vac
	on dea.location = vac.location 
	and dea.date = vac.date
where dea.continent is not null

Select *, (CumulativeVaccination/Population)*100 as Percentage
from #PercentPoopulationVaccinated
order by 2,3


--Creating View to store data for later visualizations

Create View PercentPopulationVaccinated as
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, sum(cast(new_vaccinations as float)) OVER (Partition by dea.location Order by dea.location, dea.date) as CumulativeVaccination
from PortfolioProject..CovidDeaths dea
join PortfolioProject..CovidVaccination vac
	on dea.location = vac.location 
	and dea.date = vac.date
where dea.continent is not null

Create View HighestInfectionRate as
Select location, population, Max(total_cases) as HighestInfection, Max((total_cases/population))*100 as InfectPercentage
from PortfolioProject..CovidDeaths
Group by location, Population

Create View HighestDeathRate as
Select location, Max(cast(total_deaths as int)) as TotalDeathCount
from PortfolioProject..CovidDeaths
where continent is not null
Group by location

Create View HighestDeathRateByContinent as
Select continent, Max(cast(total_deaths as int)) as TotalDeathCount, Max((total_deaths/population))*100 as DeathPerPopulation
from PortfolioProject..CovidDeaths
where continent is not null
Group by continent

Create View GlobalNumbers as
Select SUM(new_cases) as TotalCase, sum(cast(new_deaths as float)) as TotalDeaths, sum(cast(new_deaths as float))/sum(new_cases)*100 as DeathPercentage
from PortfolioProject..CovidDeaths
where continent is not null
--Group by date



Select *
from PercentPopulationVaccinated