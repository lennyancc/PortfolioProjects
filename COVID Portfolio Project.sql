SELECT *
FROM PorfolioProject..CovidDeaths$
Where continent is not null
ORDER BY 3, 4

--SELECT *
--FROM PorfolioProject..CovidVaccinations$
--ORDER BY 3, 4

--Select Data that we are going to be using

Select location, date, total_cases, new_cases, total_deaths, population
From PorfolioProject..CovidDeaths$

Order By 1, 2


-- Looking at the TotalCases vs TotalDeaths
--Shows the likelyhood of dying if you contract covid in your country
Select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
From PorfolioProject..CovidDeaths$
Where location like '%states%'
Order By 1, 2


--Looking at the TotalCases vs Population
--Shows what percentage of population got covid
Select location, date, population, total_cases, (total_cases/population)*100 as CasePercentage
From PorfolioProject..CovidDeaths$
--Where location like '%states%'
Order By 1, 2


--Looking at countries with HighestInfection Rate compared to population
Select location, population, MAX(total_cases) as HighestInfectionCount, MAX((total_cases/population)*100) as PercentPopulationInfected
From PorfolioProject..CovidDeaths$
--Where location like '%states%'
Group By location, population
Order By PercentPopulationInfected DESC



-- Lets break things down by Continent



--Showing continents with Highest Death Count per population
Select continent, MAX(cast(total_deaths as int)) as TotalDeathCount
From PorfolioProject..CovidDeaths$
Where continent is not null
--Where location like '%states%'
Group By continent
Order By TotalDeathCount desc



--Global Numbers

--showing total cases, deaths, death percentages per date
Select date, SUM(new_cases) as TotalCases, SUM(cast(new_deaths as int)) as TotalDeaths, (SUM(cast(new_deaths as int))/SUM(new_cases))*100 as DeathPercentage
From PorfolioProject..CovidDeaths$
--Where location like '%states%'
Where continent is not null
Group by date
Order By 1, 2


--showing the total cases, deaths, and death percentage 
Select SUM(new_cases) as TotalCases, SUM(cast(new_deaths as int)) as TotalDeaths, (SUM(cast(new_deaths as int))/SUM(new_cases))*100 as DeathPercentage
From PorfolioProject..CovidDeaths$
--Where location like '%states%'
Where continent is not null
Order By 1, 2


Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(cast(vac.new_vaccinations as int)) Over (Partition by dea.location 
Order by dea.location, dea.date) as RollingPeopleVacctionated, 
From PorfolioProject..CovidDeaths$ as dea
Join PorfolioProject..CovidVaccinations$ as vac 
	On dea.location = vac.location
	and dea.date = vac.date
Where dea.continent is not null
Order by 2, 3



--Use CTE


With PopvsVac (continent, location, date, population, new_vaccinations, RollingPeopleVaccinated)
as
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(cast(vac.new_vaccinations as int)) Over (Partition by dea.location 
Order by dea.location, dea.date) as RollingPeopleVaccinated 
From PorfolioProject..CovidDeaths$ as dea
Join PorfolioProject..CovidVaccinations$ as vac 
	On dea.location = vac.location
	and dea.date = vac.date
Where dea.continent is not null
--Order by 2, 3
)
Select *, (RollingPeopleVaccinated/population)*100 as PercentPopulationVaccinated
From PopvsVac



--Temp Table



Drop Table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric, 
RollingPeopleVaccinated numeric
)

Insert into #PercentPopulationVaccinated
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(cast(vac.new_vaccinations as int)) Over (Partition by dea.location 
Order by dea.location, dea.date) as RollingPeopleVaccinated 
From PorfolioProject..CovidDeaths$ as dea
Join PorfolioProject..CovidVaccinations$ as vac 
	On dea.location = vac.location
	and dea.date = vac.date
Where dea.continent is not null
--Order by 2, 3

Select *, (RollingPeopleVaccinated/population)*100 as PercentPopulationVaccinated
From #PercentPopulationVaccinated



--Creating View to Store data for later visualizations

Create view PercentPopulationVaccinated as
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(cast(vac.new_vaccinations as int)) Over (Partition by dea.location 
Order by dea.location, dea.date) as RollingPeopleVaccinated 
From PorfolioProject..CovidDeaths$ as dea
Join PorfolioProject..CovidVaccinations$ as vac 
	On dea.location = vac.location
	and dea.date = vac.date
Where dea.continent is not null
--Order by 2, 3